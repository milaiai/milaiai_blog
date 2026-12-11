+++
author = "milaiai"
title = "InsightFace"
date = "2026-03-24"
description = "InsightFace"
image = "/post/insightface/index/2026-03-24-16-49-08-t1_output.jpg"
tags = [
    "Computer Vision",
    "Deep Learning",
]
categories = [
    "AI",
]
draft = true
+++

# Overview

[InsightFace](https://insightface.ai/) is an open source 2D&3D deep face analysis toolbox, mainly based on PyTorch and MXNet.

InsightFace: The Open-Source Toolbox for State-of-the-Art Face Recognition, Swapping, and Analysis

# Deploy

- Get Source

  ```
  git clone https://github.com/deepinsight/insightface.git
  ```

- Backend

For `insightface<=0.1.5`, we use MXNet as inference backend.

Starting from insightface>=0.2, we use onnxruntime as inference backend.

You have to install `onnxruntime-gpu` manually to enable GPU inference, or install `onnxruntime` to use CPU only inference.

The master branch works with **PyTorch 1.6+** and/or **MXNet=1.6-1.8**, with **Python 3.x**.

- Install

```shell
conda create --name insightface python=3.10.13

pip install -U insightface
pip install onnxruntime-gpu
```

- Dependences

```shell
cd python-package
python3 setup.sh install
```

- test script

```py
import cv2
import numpy as np
import insightface
from insightface.app import FaceAnalysis
from insightface.data import get_image as ins_get_image

app = FaceAnalysis(providers=['CUDAExecutionProvider', 'CPUExecutionProvider'])
app.prepare(ctx_id=0, det_size=(640, 640))
img = ins_get_image('./insightface/python-package/insightface/data/t1')
faces = app.get(img)
rimg = app.draw_on(img, faces)
cv2.imwrite("./t1_output.jpg", rimg)
```

Results:

![](index/2026-03-24-16-49-08-t1_output.jpg)

# References

- [insightface-github](https://github.com/deepinsight/insightface?tab=readme-ov-file)
- https://www.insightface.ai/
- [人脸识别2：InsightFace实现人脸识别Face Recognition(含源码下载)](https://zhuanlan.zhihu.com/p/1931084577235007251)
