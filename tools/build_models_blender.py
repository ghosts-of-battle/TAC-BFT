"""Blender side of tools/build_models.py: one model per Blender run.

Do not run this by hand: tools/build_models.py writes the job file and calls

    blender -b --disable-autoexec --python tools/build_models_blender.py -- <job.json>

Needs Blender 4.2 LTS with the Arma 3 Object Builder extension (A3OB 2.5.x,
module bl_ext.user_default.Arma3ObjectBuilder). The job names one OBJ, the
objects to keep, a rotation, the material -> texture set map, masses and the
output P3D. The P3D is an MLOD with:

    Resolution 1    the source mesh (decimated only above the triangle target)
    Resolution 2    the same mesh decimated to the job's lod1 ratio
    ShadowVolume 0  the geometry box(es), closed, flat shaded
    Geometry        convex box(es) with vertex mass, autocenter = 0
    Fire Geometry   the same box(es)

With "preview" set it also renders top and side Workbench views to PNG.
tools/ never ships in a PBO.
"""

import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

A3OB_MODULE = "bl_ext.user_default.Arma3ObjectBuilder"
LOD_VISUAL = "0"
LOD_SHADOW = "4"
LOD_GEOMETRY = "6"
LOD_FIRE_GEOMETRY = "15"
SMOOTH_ANGLE_DEG = 35.0


def log(text):
    print("[build_models] " + text, flush=True)


def ensure_a3ob():
    if not hasattr(bpy.types.Object, "a3ob_properties_object"):
        bpy.ops.preferences.addon_enable(module=A3OB_MODULE)
    if not hasattr(bpy.ops.a3ob, "export_p3d"):
        raise RuntimeError("A3OB export operator missing: enable " + A3OB_MODULE)


def clear_scene():
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for mesh in list(bpy.data.meshes):
        bpy.data.meshes.remove(mesh)


def tri_count(obj):
    obj.data.calc_loop_triangles()
    return len(obj.data.loop_triangles)


def activate(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def apply_modifier(obj, mod):
    activate(obj)
    bpy.ops.object.modifier_apply(modifier=mod.name)


def import_source(job):
    bpy.ops.wm.obj_import(filepath=job["obj"])
    keep = job["keep"]
    kept = []
    for obj in list(bpy.context.scene.objects):
        if obj.type == "MESH" and any(obj.name.startswith(k) for k in keep):
            kept.append(obj)
        else:
            bpy.data.objects.remove(obj, do_unlink=True)
    if not kept:
        raise RuntimeError("no objects kept from " + job["obj"])
    log("kept: " + ", ".join(sorted(o.name for o in kept)))
    bpy.ops.object.select_all(action="DESELECT")
    for obj in kept:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = kept[0]
    if len(kept) > 1:
        bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.name = job["name"]
    obj.data.name = job["name"]
    return obj


def orient_and_place(obj, job):
    rx, ry, rz = (math.radians(a) for a in job.get("rot_deg", [0, 0, 0]))
    rot = Matrix.Rotation(rz, 4, "Z") @ Matrix.Rotation(ry, 4, "Y") @ Matrix.Rotation(rx, 4, "X")
    obj.data.transform(rot @ obj.matrix_world)
    obj.matrix_world = Matrix.Identity(4)
    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    zs = [v.co.z for v in obj.data.vertices]
    # Centred on X/Y, resting on Z = 0.
    shift = Vector((-(min(xs) + max(xs)) / 2, -(min(ys) + max(ys)) / 2, -min(zs)))
    obj.data.transform(Matrix.Translation(shift))
    obj.data.update()


def triangulate(obj):
    mod = obj.modifiers.new("tri", "TRIANGULATE")
    mod.keep_custom_normals = True
    apply_modifier(obj, mod)


def decimate(obj, ratio):
    mod = obj.modifiers.new("dec", "DECIMATE")
    mod.decimate_type = "COLLAPSE"
    mod.ratio = ratio
    mod.use_collapse_triangulate = True
    apply_modifier(obj, mod)
    # Collapse leaves the old custom normals meaningless: rebuild by angle.
    activate(obj)
    if obj.data.has_custom_normals:
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(SMOOTH_ANGLE_DEG), keep_sharp_edges=True)
    for mod in list(obj.modifiers):
        apply_modifier(obj, mod)


def set_materials(obj, job):
    prefix = job["prefix"]
    for slot in obj.material_slots:
        mat = slot.material
        if mat is None:
            continue
        key = None
        for src, dst in job["materials"].items():
            if mat.name.startswith(src):
                key = dst
        if key is None:
            raise RuntimeError("material %s has no texture set in the job" % mat.name)
        props = mat.a3ob_properties_material
        props.texture_type = "CUSTOM"
        props.color_raw = "%s\\%s_co.paa" % (prefix, key)
        props.material_path = "%s\\%s.rvmat" % (prefix, key)
        mat.name = key
        log("material %s -> %s" % (key, props.color_raw))


def make_lod(obj, lod, resolution=1):
    props = obj.a3ob_properties_object
    props.is_a3_lod = True
    props.lod = lod
    props.resolution = resolution


def bounds(obj):
    vs = [v.co for v in obj.data.vertices]
    return (Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs))),
            Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs))))


def box_object(name, boxes):
    """boxes: list of (min Vector, max Vector). One closed convex box each."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    for lo, hi in boxes:
        res = bmesh.ops.create_cube(bm, size=1.0)
        size = hi - lo
        centre = (hi + lo) / 2
        for v in res["verts"]:
            v.co = Vector((v.co.x * size.x, v.co.y * size.y, v.co.z * size.z)) + centre
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    for poly in mesh.polygons:
        poly.use_smooth = False
    return obj


def job_boxes(visual, job):
    lo, hi = bounds(visual)
    if "boxes" not in job:
        return [(lo, hi)]
    # Boxes given as fractions of the visual bounds: [x0,y0,z0, x1,y1,z1].
    size = hi - lo
    out = []
    for b in job["boxes"]:
        out.append((Vector((lo.x + size.x * b[0], lo.y + size.y * b[1], lo.z + size.z * b[2])),
                    Vector((lo.x + size.x * b[3], lo.y + size.y * b[4], lo.z + size.z * b[5]))))
    return out


def set_mass(obj, total, boxes):
    """Spread the mass over the box corners, each box by its share of the volume."""
    volumes = [(hi - lo).x * (hi - lo).y * (hi - lo).z for lo, hi in boxes]
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.verts.ensure_lookup_table()
    layer = bm.verts.layers.float.get("a3ob_mass") or bm.verts.layers.float.new("a3ob_mass")
    corners = len(bm.verts) // len(boxes)  # create_cube adds 8 verts per box, in order
    for i, v in enumerate(bm.verts):
        v[layer] = total * volumes[i // corners] / sum(volumes) / corners
    bm.to_mesh(obj.data)
    bm.free()


def add_property(obj, name, value):
    item = obj.a3ob_properties_object.properties.add()
    item.name = name
    item.value = value


def preview(visual, job):
    out_dir = job.get("preview")
    if not out_dir:
        return
    os.makedirs(out_dir, exist_ok=True)
    for slot in visual.material_slots:
        mat = slot.material
        png = job["preview_textures"].get(mat.name)
        if not png:
            continue
        mat.use_nodes = True
        nt = mat.node_tree
        nt.nodes.clear()
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = bpy.data.images.load(png)
        bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
        outn = nt.nodes.new("ShaderNodeOutputMaterial")
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
        nt.links.new(bsdf.outputs["BSDF"], outn.inputs["Surface"])
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.render.resolution_x = 900
    scene.render.resolution_y = 700
    scene.render.film_transparent = False
    lo, hi = bounds(visual)
    centre = (lo + hi) / 2
    extent = max((hi - lo).x, (hi - lo).y, (hi - lo).z)
    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = extent * 1.3
    cam = bpy.data.objects.new("cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    views = {
        "top": (Vector((0, 0, 1)), Vector((0, 1, 0))),
        "front": (Vector((0, -1, 0.0001)), Vector((0, 0, 1))),
        "side": (Vector((1, 0, 0.0001)), Vector((0, 0, 1))),
        "persp": (Vector((0.8, -1.0, 0.9)).normalized(), Vector((0, 0, 1))),
    }
    for view, (direction, _up) in views.items():
        cam.location = centre + direction * extent * 3
        cam.rotation_euler = (-direction).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = os.path.join(out_dir, "%s_%s.png" % (job["name"], view))
        bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam, do_unlink=True)


def main():
    job = json.load(open(sys.argv[sys.argv.index("--") + 1], encoding="utf-8"))
    ensure_a3ob()
    clear_scene()

    visual = import_source(job)
    orient_and_place(visual, job)
    triangulate(visual)
    src_tris = tri_count(visual)
    if src_tris > job["max_tris"]:
        decimate(visual, job["max_tris"] / src_tris)
    set_materials(visual, job)
    make_lod(visual, LOD_VISUAL, 1)
    preview(visual, job)
    tris = {"res1": tri_count(visual), "source": src_tris}

    lod1 = visual.copy()
    lod1.data = visual.data.copy()
    lod1.name = job["name"] + "_res2"
    bpy.context.scene.collection.objects.link(lod1)
    decimate(lod1, job["lod1_ratio"])
    make_lod(lod1, LOD_VISUAL, 2)
    tris["res2"] = tri_count(lod1)

    boxes = job_boxes(visual, job)
    geo = box_object(job["name"] + "_geo", boxes)
    make_lod(geo, LOD_GEOMETRY)
    set_mass(geo, job["mass"], boxes)
    add_property(geo, "autocenter", "0")

    fire = box_object(job["name"] + "_fire", boxes)
    make_lod(fire, LOD_FIRE_GEOMETRY)

    shadow = box_object(job["name"] + "_shadow", boxes)
    tri = shadow.modifiers.new("tri", "TRIANGULATE")
    apply_modifier(shadow, tri)
    make_lod(shadow, LOD_SHADOW, 0)
    tris["geometry"] = tri_count(geo)

    lo, hi = bounds(visual)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.ops.a3ob.export_p3d(
        filepath=job["out"],
        relative_paths=True,
        preserve_normals=True,
        validate_meshes=True,
        apply_transforms=True,
        apply_modifiers=True,
        sort_sections=True,
        force_lowercase=True,
        generate_components=True,
    )
    report = {"name": job["name"], "tris": tris, "size_m": [round(x, 4) for x in (hi - lo)],
              "mass_kg": job["mass"], "boxes": len(boxes)}
    log("RESULT " + json.dumps(report))
    with open(job["report"], "w", encoding="utf-8") as fh:
        json.dump(report, fh)


try:
    main()
except Exception as exc:  # report and exit non-zero so the driver sees it
    import traceback
    traceback.print_exc()
    log("FAILED: %s" % exc)
    sys.stdout.flush()
    os._exit(1)
