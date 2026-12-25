"""Build the TAC-BFT device ground models (P3D + PAA + RVMAT) from 3DMA source packs.

Run from the repo root with the user's Python 3 (numpy + Pillow; do not use -I):

    python tools/build_models.py                       # everything
    python tools/build_models.py --only atak_s20       # one model
    python tools/build_models.py --preview             # also render check PNGs
    python tools/build_models.py --skip-textures       # P3D only

Options: --downloads <dir> (default %USERPROFILE%\\Downloads, where the 3DMA
packs are unzipped), --blender <blender.exe>, --work <dir> (intermediate PNGs,
jobs and previews; default %TEMP%\\tacbft_models). Needs Blender 4.2 LTS with
Arma 3 Object Builder 2.5.x and hemtt on PATH (PAA conversion).

Output, all in addons/devices/data/models/:
    <name>.p3d                  MLOD, built by tools/build_models_blender.py
    <set>.rvmat                 Super shader, one per material
    <set>_co / _nohq / _smdi / _as .paa

The 3DMA source files are licensed assets: they are read from Downloads and
never copied into the repo. Only the converted outputs land here.
Texture rules:
    _co    base colour, resized
    _nohq  normal, DirectX (green down) as Arma wants; OpenGL sources get G inverted
    _smdi  R = 1, G = specular (from metalness and gloss), B = gloss = 1 - roughness
    _as    ambient occlusion, white when the pack has none
tools/ never ships in a PBO.
"""

import argparse
import json
import os
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image

Image.MAX_IMAGE_PIXELS = None

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(REPO, "addons", "devices", "data", "models")
MOD_PREFIX = "z\\tacbft\\addons\\devices\\data\\models"
DEFAULT_BLENDER = r"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe"
BLENDER_SCRIPT = os.path.join(REPO, "tools", "build_models_blender.py")

AS_SIZE_BLANK = 256          # white AS map when the pack has no AO
AS_DOWNSCALE = 2             # AO is low frequency: half the colour map size
SPEC_BASE = 0.06             # dielectric specular level
SPEC_METAL = 0.70            # added at full metalness
SPEC_GLOSS_FLOOR = 0.25      # rough surfaces keep this share of specular

S20 = "Case_KAGWERKS_GalaxyS20_v02/Case_KAGWERKS_GalaxyS20_v02"
S20_TX = S20 + "/Textures/PBR_Case_KAGWERKS_GalaxyS20_tx/Case_KAGWERKS_GalaxyS20_"
JUG = "Case_Juggernaut_ArmorMount_v01/Case_Juggernaut_ArmorMount_v01"
JUG_TX = JUG + "/Textures/PBR_Juggernaut_PALS_tx/"
MPU = "Radio_MPU5_v01/Radio_MPU5_v01"

# normal: "dx" = DirectX file used as is, "gl" = OpenGL file, green inverted.
# MPU5 ships one normal map: it tests as OpenGL (curl check
# of the map as a height-field gradient; the same check picks the right file
# of the S20 and S23 DirectX/OpenGL pairs).
TEXTURE_SETS = {
    "atak_s20": {"size": 2048, "co": S20_TX + "BaseColor.png", "normal": S20_TX + "DirectX_Normal.png",
                 "conv": "dx", "metal": S20_TX + "Metalness.png", "rough": S20_TX + "Roughness.png",
                 "ao": S20_TX + "AO.png"},
    "atak_jugg_mount": {"size": 2048, "co": JUG_TX + "Case_Jug_BaseColor.png",
                        "normal": JUG_TX + "Case_Jug_DirectX_Normal.png", "conv": "dx",
                        "metal": JUG_TX + "Case_Jug_Metalness.png", "rough": JUG_TX + "Case_Jug_Roughness.png",
                        "ao": JUG_TX + "Case_Jug_AO.png"},
    "atak_jugg_phone": {"size": 2048, "co": JUG_TX + "Phone_S23_BaseColor.png",
                        "normal": JUG_TX + "Phone_S23_DirectX_Normal.png", "conv": "dx",
                        "metal": JUG_TX + "Phone_S23_Metalness.png", "rough": JUG_TX + "Phone_S23_Roughness.png",
                        "ao": JUG_TX + "Phone_S23_AO.png"},
}

# keep: object name prefixes taken from the OBJ (everything else is dropped).
# rot_deg: X, Y, Z rotation (applied in that order) so the item lies flat. The phone
# and tablet packs are modelled folded, mount plate over the screen: they rest on
# that plate, back up.
# max_tris: Resolution 1 is decimated only above this. lod1_ratio: Resolution 2.
# mass: kg, spread over the geometry box vertices.
MODELS = {
    "atak_s20": {
        "obj": S20 + "/Mesh/Case_KAGWERKS_GalaxyS20.obj",
        "keep": ["KAGWERKS_GalaxyS20_Phone", "KAGWERKS_GalaxyS20_Clamp",
                 "Case_KAGWERKS_GalaxyS20_Arm", "Case_KAGWERKS_GalaxyS20_Mount"],
        "materials": {"MI_Case_KAGWERKS_GalaxyS20_Tan": "atak_s20"},
        "rot_deg": [-90, 0, 0], "max_tris": 6000, "lod1_ratio": 0.35, "mass": 0.35,
    },
    "atak_jugg": {
        "obj": JUG + "/Mesh/Case_Juggernaut_ArmorMount.obj",
        "keep": ["PALS_Mount_Back", "PALS_Mount_Arm_Main", "S23_Phone_Case",
                 "S23_Phone_Cover_Phone_Cover", "S23_Phone_Conector_Conector_Body"],
        "materials": {"MI_Mount_Jugg": "atak_jugg_mount", "MI_Phone_S23": "atak_jugg_phone"},
        "rot_deg": [-90, 0, 0], "max_tris": 6000, "lod1_ratio": 0.35, "mass": 0.4,
    },
}

RVMAT = """ambient[]={1,1,1,1};
diffuse[]={1,1,1,1};
forcedDiffuse[]={0,0,0,0};
emmisive[]={0,0,0,1};
specular[]={0.8,0.8,0.8,1};
specularPower=100;
PixelShaderID="Super";
VertexShaderID="Super";
class Stage1
{{
    texture="{p}\\{s}_nohq.paa";
    uvSource="tex";
    class uvTransform
    {{
        aside[]={{1,0,0}};
        up[]={{0,1,0}};
        dir[]={{0,0,0}};
        pos[]={{0,0,0}};
    }};
}};
class Stage2
{{
    texture="#(argb,8,8,3)color(0.5,0.5,0.5,1,DT)";
    uvSource="tex";
    class uvTransform
    {{
        aside[]={{1,0,0}};
        up[]={{0,1,0}};
        dir[]={{0,0,0}};
        pos[]={{0,0,0}};
    }};
}};
class Stage3
{{
    texture="#(argb,8,8,3)color(0,0,0,0,MC)";
    uvSource="tex";
    class uvTransform
    {{
        aside[]={{1,0,0}};
        up[]={{0,1,0}};
        dir[]={{0,0,0}};
        pos[]={{0,0,0}};
    }};
}};
class Stage4
{{
    texture="{p}\\{s}_as.paa";
    uvSource="tex";
    class uvTransform
    {{
        aside[]={{1,0,0}};
        up[]={{0,1,0}};
        dir[]={{0,0,0}};
        pos[]={{0,0,0}};
    }};
}};
class Stage5
{{
    texture="{p}\\{s}_smdi.paa";
    uvSource="tex";
    class uvTransform
    {{
        aside[]={{1,0,0}};
        up[]={{0,1,0}};
        dir[]={{0,0,0}};
        pos[]={{0,0,0}};
    }};
}};
class Stage6
{{
    texture="#(ai,64,64,1)fresnel(1.3,0.7)";
    uvSource="none";
}};
class Stage7
{{
    texture="a3\\data_f\\env_co.paa";
    useWorldEnvMap="true";
    uvSource="tex";
    class uvTransform
    {{
        aside[]={{1,0,0}};
        up[]={{0,1,0}};
        dir[]={{0,0,0}};
        pos[]={{0,0,0}};
    }};
}};
"""


def log(text):
    print("[build_models] " + text, flush=True)


def load(path, mode, size):
    img = Image.open(path).convert(mode)
    if img.size != (size, size):
        img = img.resize((size, size), Image.LANCZOS)
    return img


def make_normal(src, conv, size):
    arr = np.asarray(load(src, "RGB", size)).astype(np.float32) / 127.5 - 1.0
    if conv == "gl":
        arr[..., 1] = -arr[..., 1]
    arr /= np.maximum(np.linalg.norm(arr, axis=2, keepdims=True), 1e-6)
    return Image.fromarray(np.clip((arr + 1.0) * 127.5 + 0.5, 0, 255).astype(np.uint8), "RGB")


def make_smdi(metal_path, rough_path, size):
    metal = np.asarray(load(metal_path, "L", size)).astype(np.float32) / 255.0
    gloss = 1.0 - np.asarray(load(rough_path, "L", size)).astype(np.float32) / 255.0
    spec = (SPEC_BASE + SPEC_METAL * metal) * (SPEC_GLOSS_FLOOR + (1.0 - SPEC_GLOSS_FLOOR) * gloss)
    out = np.stack([np.ones_like(spec), spec, gloss], axis=2)
    return Image.fromarray(np.clip(out * 255.0 + 0.5, 0, 255).astype(np.uint8), "RGB")


def to_paa(img, work, name):
    png = os.path.join(work, name + ".png")
    img.save(png)
    paa = os.path.join(OUT_DIR, name + ".paa")
    if os.path.exists(paa):  # hemtt will not overwrite
        os.remove(paa)
    subprocess.run(["hemtt", "utils", "paa", "convert", png, paa], cwd=REPO, check=True,
                   stdout=subprocess.DEVNULL)
    log("%s.paa %d KB" % (name, os.path.getsize(paa) // 1024))
    return png


def build_textures(key, ts, downloads, work):
    size = ts["size"]
    src = lambda rel: os.path.join(downloads, rel)
    co = to_paa(load(src(ts["co"]), "RGB", size), work, key + "_co")
    to_paa(make_normal(src(ts["normal"]), ts["conv"], size), work, key + "_nohq")
    to_paa(make_smdi(src(ts["metal"]), src(ts["rough"]), size), work, key + "_smdi")
    if ts["ao"]:
        ao = load(src(ts["ao"]), "L", size // AS_DOWNSCALE).convert("RGB")
    else:
        ao = Image.new("RGB", (AS_SIZE_BLANK, AS_SIZE_BLANK), (255, 255, 255))
    to_paa(ao, work, key + "_as")
    with open(os.path.join(OUT_DIR, key + ".rvmat"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write(RVMAT.replace("{p}", MOD_PREFIX).replace("{s}", key).replace("{{", "{").replace("}}", "}"))
    return co


def build_model(name, model, args, work):
    job = dict(model)
    job["name"] = name
    job["obj"] = os.path.join(args.downloads, model["obj"])
    job["prefix"] = MOD_PREFIX
    job["out"] = os.path.join(OUT_DIR, name + ".p3d")
    job["report"] = os.path.join(work, name + "_report.json")
    job["preview"] = os.path.join(work, "preview") if args.preview else ""
    job["preview_textures"] = {k: os.path.join(work, k + "_co.png") for k in set(model["materials"].values())}
    job_path = os.path.join(work, name + "_job.json")
    with open(job_path, "w", encoding="utf-8") as fh:
        json.dump(job, fh, indent=1)
    cmd = [args.blender, "-b", "--disable-autoexec", "--python", BLENDER_SCRIPT, "--", job_path]
    run = subprocess.run(cmd, capture_output=True, text=True, errors="replace")
    lines = [l for l in run.stdout.splitlines() if "[build_models]" in l or "Error" in l or "LOD" in l]
    for line in lines:
        print("    " + line)
    if run.returncode != 0 or not os.path.exists(job["report"]):
        print(run.stdout[-4000:])
        print(run.stderr[-4000:])
        raise SystemExit("Blender failed for " + name)
    return json.load(open(job["report"], encoding="utf-8"))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--downloads", default=os.path.join(os.path.expanduser("~"), "Downloads"))
    ap.add_argument("--blender", default=DEFAULT_BLENDER)
    ap.add_argument("--work", default=os.path.join(tempfile.gettempdir(), "tacbft_models"))
    ap.add_argument("--only", nargs="*", default=None)
    ap.add_argument("--preview", action="store_true")
    ap.add_argument("--skip-textures", action="store_true")
    args = ap.parse_args()

    os.makedirs(OUT_DIR, exist_ok=True)
    os.makedirs(args.work, exist_ok=True)
    names = args.only or list(MODELS)
    for name in names:
        model = MODELS[name]
        if not args.skip_textures:
            for key in sorted(set(model["materials"].values())):
                log("textures " + key)
                build_textures(key, TEXTURE_SETS[key], args.downloads, args.work)
        log("model " + name)
        report = build_model(name, model, args, args.work)
        log("%s.p3d %d KB %s" % (name, os.path.getsize(os.path.join(OUT_DIR, name + ".p3d")) // 1024,
                                 json.dumps(report)))


if __name__ == "__main__":
    sys.exit(main())
