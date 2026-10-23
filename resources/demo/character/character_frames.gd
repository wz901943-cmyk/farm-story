extends RefCounted
## 与已确认浏览器小样相同的显式取景和脚底锚点。
const DATA = {
  "version": 2,
  "image": "res://resources/demo/character/女主角-四方向图集-v2.png",
  "imageWidth": 1402,
  "imageHeight": 1122,
  "nominalHeight": 260,
  "frameRateAtDefaultSpeed": 5,
  "frames": {
    "down": [
      {
        "x": 14,
        "y": 100,
        "w": 380,
        "h": 610,
        "anchorX": 195,
        "anchorY": 590,
        "referenceHeight": 570,
        "image": "res://resources/demo/character/女主角-向下走修订-v1.png",
        "kind": "idle",
        "pose": "neutral"
      },
      {
        "x": 404,
        "y": 100,
        "w": 380,
        "h": 610,
        "anchorX": 195,
        "anchorY": 590,
        "referenceHeight": 570,
        "image": "res://resources/demo/character/女主角-向下走修订-v1.png",
        "kind": "walk",
        "pose": "screen-left-lead"
      },
      {
        "x": 14,
        "y": 100,
        "w": 380,
        "h": 610,
        "anchorX": 195,
        "anchorY": 590,
        "referenceHeight": 570,
        "image": "res://resources/demo/character/女主角-向下走修订-v1.png",
        "kind": "walk",
        "pose": "neutral"
      },
      {
        "x": 1184,
        "y": 100,
        "w": 380,
        "h": 610,
        "anchorX": 195,
        "anchorY": 590,
        "referenceHeight": 570,
        "image": "res://resources/demo/character/女主角-向下走修订-v1.png",
        "kind": "walk",
        "pose": "screen-right-lead"
      },
      {
        "x": 14,
        "y": 100,
        "w": 380,
        "h": 610,
        "anchorX": 195,
        "anchorY": 590,
        "referenceHeight": 570,
        "image": "res://resources/demo/character/女主角-向下走修订-v1.png",
        "kind": "walk",
        "pose": "neutral"
      }
    ],
    "left": [
      {
        "x": 43,
        "y": 286,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 273,
        "kind": "idle"
      },
      {
        "x": 306,
        "y": 286,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 273,
        "kind": "walk"
      },
      {
        "x": 569,
        "y": 286,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 273,
        "kind": "walk"
      },
      {
        "x": 832,
        "y": 286,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 273,
        "kind": "walk"
      },
      {
        "x": 1095,
        "y": 286,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 273,
        "kind": "walk"
      }
    ],
    "right": [
      {
        "x": 43,
        "y": 566,
        "w": 264,
        "h": 272,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "idle"
      },
      {
        "x": 306,
        "y": 566,
        "w": 264,
        "h": 272,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "walk"
      },
      {
        "x": 569,
        "y": 566,
        "w": 264,
        "h": 272,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "walk"
      },
      {
        "x": 832,
        "y": 566,
        "w": 264,
        "h": 272,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "walk"
      },
      {
        "x": 1095,
        "y": 566,
        "w": 264,
        "h": 272,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "walk"
      }
    ],
    "up": [
      {
        "x": 43,
        "y": 838,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "idle"
      },
      {
        "x": 306,
        "y": 838,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "walk"
      },
      {
        "x": 569,
        "y": 838,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "walk"
      },
      {
        "x": 832,
        "y": 838,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "walk"
      },
      {
        "x": 1095,
        "y": 838,
        "w": 264,
        "h": 280,
        "anchorX": 132,
        "anchorY": 267,
        "kind": "walk"
      }
    ]
  },
  "note": "Original AI atlas is not a regular grid. Explicit rectangles and fixed row anchors; no independent per-frame scaling or sprite pixel rewriting.",
  "corrections": {
    "date": "2026-10-23",
    "down_cycle": [
      "screen-left-lead",
      "neutral",
      "screen-right-lead",
      "neutral"
    ],
    "reason": "Original four down frames repeatedly placed the same screen-side foot forward. Replace with alternating contacts and shared neutral passing pose.",
    "other_directions": "unchanged"
  }
}
