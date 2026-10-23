extends RefCounted
## 简笔平涂行走；原图原字节、显式取景和脚底锚点。
const DATA = {
  "version": 3,
  "image": "res://resources/demo/character/女主角-四方向平涂-v1.png",
  "imageWidth": 1402,
  "imageHeight": 1122,
  "nominalHeight": 266,
  "frameRateAtDefaultSpeed": 5,
  "frames": {
    "down": [
      {
        "x": 24,
        "y": 105,
        "w": 368,
        "h": 584,
        "anchorX": 183.5,
        "anchorY": 580,
        "referenceHeight": 584,
        "kind": "idle",
        "image": "res://resources/demo/character/女主角-正面行走平涂-v1.png",
        "pose": "neutral"
      },
      {
        "x": 410,
        "y": 105,
        "w": 369,
        "h": 592,
        "anchorX": 184.0,
        "anchorY": 588,
        "referenceHeight": 584,
        "kind": "walk",
        "image": "res://resources/demo/character/女主角-正面行走平涂-v1.png",
        "pose": "screen-left-lead"
      },
      {
        "x": 24,
        "y": 105,
        "w": 368,
        "h": 584,
        "anchorX": 183.5,
        "anchorY": 580,
        "referenceHeight": 584,
        "kind": "walk",
        "image": "res://resources/demo/character/女主角-正面行走平涂-v1.png",
        "pose": "neutral"
      },
      {
        "x": 1192,
        "y": 105,
        "w": 371,
        "h": 592,
        "anchorX": 185.0,
        "anchorY": 588,
        "referenceHeight": 584,
        "kind": "walk",
        "image": "res://resources/demo/character/女主角-正面行走平涂-v1.png",
        "pose": "screen-right-lead"
      },
      {
        "x": 24,
        "y": 105,
        "w": 368,
        "h": 584,
        "anchorX": 183.5,
        "anchorY": 580,
        "referenceHeight": 584,
        "kind": "walk",
        "image": "res://resources/demo/character/女主角-正面行走平涂-v1.png",
        "pose": "neutral"
      }
    ],
    "left": [
      {
        "x": 105,
        "y": 306,
        "w": 182,
        "h": 270,
        "anchorX": 90.5,
        "anchorY": 266,
        "referenceHeight": 266,
        "kind": "idle"
      },
      {
        "x": 370,
        "y": 306,
        "w": 186,
        "h": 272,
        "anchorX": 92.5,
        "anchorY": 268,
        "referenceHeight": 266,
        "kind": "walk"
      },
      {
        "x": 626,
        "y": 307,
        "w": 184,
        "h": 269,
        "anchorX": 91.5,
        "anchorY": 265,
        "referenceHeight": 266,
        "kind": "walk"
      },
      {
        "x": 882,
        "y": 307,
        "w": 185,
        "h": 271,
        "anchorX": 92.0,
        "anchorY": 269,
        "referenceHeight": 266,
        "kind": "walk"
      },
      {
        "x": 1144,
        "y": 308,
        "w": 185,
        "h": 269,
        "anchorX": 92.0,
        "anchorY": 265,
        "referenceHeight": 266,
        "kind": "walk"
      }
    ],
    "right": [
      {
        "x": 90,
        "y": 574,
        "w": 187,
        "h": 272,
        "anchorX": 93.0,
        "anchorY": 270,
        "referenceHeight": 266,
        "kind": "idle"
      },
      {
        "x": 355,
        "y": 574,
        "w": 186,
        "h": 272,
        "anchorX": 92.5,
        "anchorY": 270,
        "referenceHeight": 266,
        "kind": "walk"
      },
      {
        "x": 613,
        "y": 574,
        "w": 187,
        "h": 272,
        "anchorX": 93.0,
        "anchorY": 268,
        "referenceHeight": 266,
        "kind": "walk"
      },
      {
        "x": 871,
        "y": 575,
        "w": 185,
        "h": 271,
        "anchorX": 92.0,
        "anchorY": 270,
        "referenceHeight": 266,
        "kind": "walk"
      },
      {
        "x": 1135,
        "y": 575,
        "w": 186,
        "h": 271,
        "anchorX": 92.5,
        "anchorY": 271,
        "referenceHeight": 266,
        "kind": "walk"
      }
    ],
    "up": [
      {
        "x": 93,
        "y": 843,
        "w": 192,
        "h": 268,
        "anchorX": 95.5,
        "anchorY": 264,
        "referenceHeight": 266,
        "kind": "idle"
      },
      {
        "x": 357,
        "y": 843,
        "w": 195,
        "h": 268,
        "anchorX": 97.0,
        "anchorY": 264,
        "referenceHeight": 266,
        "kind": "walk"
      },
      {
        "x": 615,
        "y": 842,
        "w": 192,
        "h": 269,
        "anchorX": 95.5,
        "anchorY": 265,
        "referenceHeight": 266,
        "kind": "walk"
      },
      {
        "x": 874,
        "y": 843,
        "w": 192,
        "h": 268,
        "anchorX": 95.5,
        "anchorY": 264,
        "referenceHeight": 266,
        "kind": "walk"
      },
      {
        "x": 1129,
        "y": 843,
        "w": 192,
        "h": 268,
        "anchorX": 95.5,
        "anchorY": 264,
        "referenceHeight": 266,
        "kind": "walk"
      }
    ]
  },
  "note": "Original AI PNG bytes preserved. Explicit rectangles with per-pose foot anchors; shared scale per source row, no per-pose scaling. Flat fills and shared 17-color runtime shader.",
  "corrections": {
    "date": "2026-10-23",
    "down_cycle": [
      "screen-left-lead",
      "neutral",
      "screen-right-lead",
      "neutral"
    ],
    "reason": "The new atlas repeated same-side front contact. Separate flat redraw preserves original opposite shoe contacts; passing phases share idle to avoid head drift."
  }
}
