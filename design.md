# Horizon Design System

> Version 1.0
> 

---

# Design Principles

### Calm before Delight

Mặc định yên tĩnh.

Hiệu ứng đặc biệt chỉ xuất hiện khi thật sự có ý nghĩa.

---

### Space over Density

Nhiều khoảng trống.

Không cố gắng nhồi nhiều thông tin.

---

### Emotion over Productivity

UI truyền cảm giác hơn là dashboard.

Người dùng nên cảm thấy đang ghé thăm một nơi.

Không phải quản lý công việc.

---

### Depth through Light

Chiều sâu được tạo bằng:

- ánh sáng
- blur
- glow
- opacity

Không phải border dày hoặc shadow nặng.

---

### Organic Motion

Mọi animation đều mang cảm giác tự nhiên.

Không có transition "robotic".

---

# Grid

## Mobile

Width

390px

Base Grid

8pt

Spacing Scale

```
4
8
12
16
20
24
32
40
48
64
80
96
```

Border Radius

```
8
12
16
20
24
32
999
```

---

# Color System

## Background

Primary

```
#060814
```

Secondary

```
#0B1022
```

Surface

```
#11172B
```

Elevated

```
#171F38
```

Overlay

```
rgba(255,255,255,.05)
```

---

## Text

Primary

```
#FFFFFF
```

Secondary

```
rgba(255,255,255,.72)
```

Tertiary

```
rgba(255,255,255,.45)
```

Disabled

```
rgba(255,255,255,.24)
```

---

## Accent

Warm Core

```
#FFD56B
```

Gold

```
#FFBE3D
```

Orange

```
#FF9642
```

Pink

```
#FF76A6
```

Nebula Blue

```
#6C8DFF
```

Nebula Purple

```
#8D6BFF
```

Nebula Cyan

```
#6FDFFF
```

Memory Green

```
#7BE4AE
```

---

## Semantic

Success

```
#72D38A
```

Warning

```
#FFC857
```

Danger

```
#FF7A7A
```

Info

```
#6AAEFF
```

---

# Gradients

## Star

```
#FFF5C8

↓

#FFD56B

↓

#FFAA42

↓

#FF7B7B
```

---

## Nebula

```
#6C8DFF

↓

#A66BFF

↓

Transparent
```

---

## Universe

```
#060814

↓

#091327

↓

#0C1535
```

---

# Typography

Typeface

Inter

Fallback

System UI

---

## Display

40

Weight

600

Line Height

110%

---

## Heading 1

32

600

120%

---

## Heading 2

24

600

130%

---

## Heading 3

20

600

130%

---

## Title

18

600

140%

---

## Body

16

400

160%

---

## Body Small

14

400

160%

---

## Caption

12

500

150%

---

## Overline

11

600

Letter spacing

8%

Uppercase

---

# Elevation

## Level 0

None

---

## Level 1

Background Blur

12px

Overlay

5%

---

## Level 2

Blur

24px

Glow

Low

---

## Level 3

Large Glow

Soft

No hard shadow

---

# Border

Default

```
1px

rgba(255,255,255,.08)
```

Strong

```
rgba(255,255,255,.16)
```

---

# Blur

Small

```
8px
```

Medium

```
16px
```

Large

```
24px
```

Huge

```
40px
```

---

# Glow

Small

```
0 0 24 rgba(...)
```

Medium

```
0 0 48 rgba(...)
```

Large

```
0 0 96 rgba(...)
```

Extra Large

```
0 0 160 rgba(...)
```

---

# Iconography

Style

Rounded

2px Stroke

24x24

Simple

Minimal

No filled icon except active state

---

# Buttons

## Primary

Height

56

Radius

20

Background

White

Text

Dark

---

## Secondary

Height

56

Background

White 8%

Border

1px White 10%

---

## Ghost

Transparent

No border

---

## Floating Action Button

Size

64

Circle

Soft Glow

---

# Cards

## Standard

Radius

24

Background

Surface

Border

1 White 8%

Padding

24

---

## Glass Card

Background

White 5%

Blur

20

Border

White 8%

---

## Memory Card

Background

Gradient Surface

Soft Glow

---

# Input

Height

56

Radius

18

Background

Surface

Placeholder

45%

Focus Border

Accent

---

# Chips

Height

32

Radius

999

Filled

Glass

Outlined

White 12%

---

# Avatar

Sizes

```
32
40
48
64
96
```

---

# Star Component

Layers

Core

Halo

Glow

Dust

Particles

Ring

Pulse

Mỗi layer phải độc lập trong Figma.

---

# Motion Tokens

Fast

150ms

Default

300ms

Slow

600ms

Ambient

4000~8000ms

Easing

```
ease-out
```

```
ease-in-out
```

Không dùng bounce.

---

# Opacity Scale

```
4%
8%
12%
16%
24%
32%
45%
72%
100%
```

---

# Illustration Style

Soft

Dreamy

Organic

Volumetric

Never Flat

---

# Component Radius

| Component | Radius |
| --- | --- |
| Button | 20 |
| Card | 24 |
| Modal | 32 |
| Input | 18 |
| Chip | 999 |
| FAB | Circle |

---

# Visual Keywords

- Cosmic
- Quiet
- Emotional
- Warm
- Spacious
- Organic
- Atmospheric
- Premium
- Soft Light
- Glass
- Depth
- Living Universe