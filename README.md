<h1 align="center">
  <img src="./assets/logo.png" alt="WorldUAV logo" width="56" align="absmiddle">
  WorldUAV: Scaling UAV Data Synthesis via World Models
</h1>

<p align="center">
  <a href="https://arxiv.org/abs/2611.33682">
    <img src="https://img.shields.io/badge/arXiv-2611.33682-B31B1B?style=for-the-badge" alt="arXiv: 2611.33682">
  </a>
  <a href="https://bienluky.github.io/WorldUAV/">
    <img src="https://img.shields.io/badge/Project%20Page-WorldUAV-76558F?style=for-the-badge" alt="Project Page">
  </a>
  <a href="https://modelscope.cn/datasets/BienLuky/WorldUAV">
    <img src="https://img.shields.io/badge/ModelScope-Dataset-2563EB?style=for-the-badge" alt="Download on ModelScope">
  </a>
</p>

## 🌍 About WorldUAV

**WorldUAV** is a large-scale synthetic dataset for **UAV detection and tracking**, built with world models. It integrates UAVs into real-world videos, preserving realistic backgrounds, illumination, and scene dynamics while generating plausible UAV motion and consistent appearance across frames.

- **6,878 UAV videos and 205,778 UAV images**, with bounding-box annotations and semantic metadata.
- **Diverse coverage:** 7 scene categories, 5 weather conditions, 4 lighting conditions, 12 UAV models, and 8 viewpoint categories.
- **Automated construction:** an agent orchestrated by a multimodal large language model acquires source videos, plans UAV trajectories, invokes world-model synthesis, and verifies the generated results.
- **Efficient synthesis:** approximately **15 seconds per image**, with an **API cost of USD 0.0005 per image** under our experimental setup.
- **Practical value:** experiments show improved UAV detection performance, supporting the use of synthesized data for real-world UAV perception.

| Collection | Contents | Scale |
| --- | --- | ---: |
| **WorldUAV Video** | Synthesized UAV clips with temporal bounding-box annotations | **6,878 videos** |
| **WorldUAV Image — Train** | Training images and detection labels | **190,778 images** |
| **WorldUAV Image — Validation** | Validation images and detection labels | **5,000 images** |
| **WorldUAV Image — Test** | Test images and detection labels | **10,000 images** |

The dataset provides metadata describing the background scene, weather, illumination, synthesis prompt, UAV model, and viewpoint where available. Video annotations are stored as JSON records; image detection labels use the YOLO format.

### ✉️ Synthesis for Your Scenes and UAVs

**We support data synthesis for specific scenes and specific UAV types.** Source videos and UAV reference images can be supplied to tailor the generated data to your target environment and UAV appearance.

If you are interested in customized data synthesis or research collaboration, please contact **Xuewen Liu** at **[liuxuewen2023@ia.ac.cn](mailto:liuxuewen2023@ia.ac.cn)**. Please include a brief description of your target scenes, UAV types, and data requirements.

## 🛠️ Construction Pipeline

<p align="center">
  <img src="./assets/pipeline.png" alt="WorldUAV construction pipeline: source acquisition, trajectory planning, world-model synthesis, and quality verification" width="100%">
</p>

The **WorldUAV Agent** coordinates four stages:

1. **Acquire:** collect real-world source videos and select UAV reference images.
2. **Plan:** understand the scene, identify suitable flight regions, and generate trajectories, masks, and synthesis prompts.
3. **Synthesize:** invoke the world model to generate UAVs in the selected video region, composite the result into the source frames, and initialize bounding-box annotations.
4. **Verify:** assess UAV recognizability and temporal coherence, retain accepted videos, and select image frames for the detection dataset.

## 📥 Download

Access the dataset on **[ModelScope — BienLuky/WorldUAV](https://modelscope.cn/datasets/BienLuky/WorldUAV)**.

### Command Line

Install the ModelScope SDK:

```bash
python -m pip install --upgrade modelscope
```

Download the dataset archives to `./WorldUAV`:

```bash
modelscope download \
  --dataset BienLuky/WorldUAV \
  --local_dir ./WorldUAV
```

To download only the image collection or only the video collection, run the corresponding command:

```bash
# Image collection only
modelscope download --dataset BienLuky/WorldUAV \
  --include 'WorldUAV_Image/*' --local_dir ./WorldUAV

# Video collection only
modelscope download --dataset BienLuky/WorldUAV \
  --include 'WorldUAV_Video/*' --local_dir ./WorldUAV
```

Change `--local_dir` to your preferred destination. See the [official ModelScope command-line documentation](https://github.com/modelscope/modelscope/blob/master/docs/source/command.md#download) for file-selection options.

### Python

Alternatively, download the dataset using the SDK:

```python
from modelscope.hub.snapshot_download import dataset_snapshot_download

dataset_dir = dataset_snapshot_download(
    dataset_id="BienLuky/WorldUAV",
    local_dir="./WorldUAV",
)
print(f"Dataset downloaded to: {dataset_dir}")
```

### Extract

After downloading all archives for the collection you need, run the following commands from this GitHub repository's root directory (requires `unzip`):

```bash
# Restore the complete image collection
bash scripts/pack_worlduav_group.sh image

# Restore the complete video collection
bash scripts/pack_worlduav_group.sh video
```

The script extracts all groups into `./WorldUAV`, preserving the original dataset structure:

```text
WorldUAV/
├── WorldUAV_Image/
│   ├── data.yaml
│   ├── images/
│   │   ├── train/
│   │   ├── val/
│   │   └── test/
│   ├── labels/
│   │   ├── train/
│   │   ├── val/
│   │   └── test/
│   └── annotations/train/
└── WorldUAV_Video/
    ├── 001/
    ├── ...
    └── 028/
```

ZIP files are retained after extraction. Re-running either command restores the archived files again. If you downloaded to another location, set `WORLDUAV_OUTPUT` to that directory before running the commands.

## Citation

```bibtex
@misc{liu2026worlduavscalinguavdata,
  title={WorldUAV: Scaling UAV Data Synthesis via World Models},
  author={Xuewen Liu and Mengjuan Chen and Jing Zhang and Mengzhe Shen and Zekun Xu and Zibo Chen and Zuoxiu Zhang and Yue Dong and Zhikai Li and Qingyi Gu},
  year={2026},
  eprint={2611.33682},
  archivePrefix={arXiv},
  primaryClass={cs.CV},
  url={https://arxiv.org/abs/2611.33682},
}
```
