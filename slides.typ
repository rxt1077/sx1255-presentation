#import "@preview/zap:0.5.0"
#import "@preview/polylux:0.4.0": *
#import "@preview/friendly-polylux:0.1.0" as friendly
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import friendly: titled-block

#show: friendly.setup.with(
  short-title: [Intro to DSP],
  short-speaker: [Ryan Tolboom N2BP],
)

#set text(size: 30pt, font: "Andika")
#show raw: set text(font: "Fantasque Sans Mono")
#show math.equation: set text(font: "Lete Sans Math")

// these are from the theme
#let accent1 = rgb("637A9F")
#let accent2 = rgb("E8C872")
#let accent3 = rgb("80B9AD")
#let accent4 = rgb("B3E2A7")

// make links a little more apparent
#show link: set text(fill: accent2)
#show link: underline

#friendly.title-slide(
  title: [Introduction to Digital Signal Processing],
  speaker: [Ryan Tolboom (N2BP)],
  conference: [IEEE AP-S Networking Night],
  speaker-website: "k2mff.njit.edu",
  slides-url: "https://github.com/rxt1077/sx1255-presentation",
  qr-caption: text(font: "Excalifont")[Get these slides],
  logo: image("images/njit-logo.svg"),
)

// blue looks better, but it's the background in the title
#show link: set text(fill: accent3)

#slide[
  = About Me

  #toolbox.side-by-side[
    #set text(size: 25pt)
    #set list(spacing: 2em)
    #item-by-item[
      - Teach at New Jersey Institute of Technology
      - Co-Advisor for #link("https://k2mff.njit.edu")[K2MFF: The NJIT Amateur Radio Club]
      - Avid Open Source Contributor (WSJT-X, Meshtastic, AIOC, K3NG Keyer, OpenRTX)
    ]
  ][
    #grid(
      columns: 2,
      align(horizon, image("images/k2mff-logo.png")),
      image("images/tux.png"),
      grid.cell(
        colspan: 2,
        align(center, image("images/digital.svg"))
      ),
    )
  ]
]

#let dsp-fundamentals(image-file, items, extra: []) = {
  slide[
    = DSP Fundamentals

    #grid(columns: 2,
      image(height: 70%, image-file),
      align(horizon, item-by-item(items)),
    )
    #extra
  ]
}

#dsp-fundamentals("images/dsp-1.svg", [
  - In the time domain
  - Analog
  - 1Hz frequency
  - Varying from +1V to -1V
  - How do we make it digital?
])

#dsp-fundamentals("images/dsp-2.svg", [
  - Sample periodically
  - Sample rate here is 8Hz
  - In theory (Nyquist) the sample rate must by 2x the BW of the signal
])

#dsp-fundamentals("images/dsp-3.svg", [
  - Our data is now discrete (typically we use a stem plot)
  - We may have introduced aliasing error!
  - It's not completely digital (voltage is continuous)
])

#slide[
  = Analog RF engineers right now

  #align(center, image(height: 75%, "images/my-boy.jpg"))
]

#dsp-fundamentals("images/dsp-4.svg", [
  - Define levels for our signal
  - log#sub[2]\(levels\) = bits
  - We will introduce quantization error!
])

#dsp-fundamentals("images/dsp-5.svg", [
  - Points are the actual data
  - Lines are a linear interpolation
  - Can represented as an array = `[4, 6, 7, 6, 1, 0, 1...]`
  - We've captured the signal right!?
])

#slide[
  = But first...

  let's check in with the analog folks again:

  #align(center, image(height: 66%, "images/stop.jpg"))
]

#dsp-fundamentals("images/dsp-5.svg", [
  - What is the power of the signal at A, B, C?
  - Which way is this signal going?
], extra: [
    #one-by-one[
      #place(top + left, dx: 36mm, dy: 78mm)[A]
      #place(top + left, dx: 70mm, dy: 78mm)[B]
      #place(top + left, dx: 103mm, dy: 78mm)[C]
    ][
      #place(top + left, dx: 38mm, dy: 20mm)[\<-- This way?]
      #place(top + left, dx: 38mm, dy: 128mm)[\That way? -->]
    ]
])

#dsp-fundamentals("images/dsp-6.svg", [
  - We have a _real_ signal
  - We need a _complex_ signal
  - (I)n phase and (Q)uadrature components
  - $cos(2 pi f t + phi) = I cos(2 pi f t) + Q sin(2 pi f t)$
])

#slide[
  = Generating FSK Signals

  #toolbox.side-by-side[
    #align(horizon, item-by-item[
      - Continuous Phase FSK
      - Direct Digital Synthesis
      - Rotating Phasor
    ])
  ][
    #align(horizon+center, image(height: 80%, "images/2fsk.png"))
  ]
]

#slide[
  = Continuous Phase FSK (real)

  #toolbox.side-by-side[
    #align(horizon, image("images/discontinuity.png"))
  ][
    #set text(size: 23pt)
    #item-by-item[
      - Why not just use $s(t) = cos(2 pi f t)$ and switch out frequency?
      - We can smooth out phase transitions through integration
      - $s(t) = cos(2 pi f_c t - 2 pi Delta f integral_(-oo)^t m_alpha dif alpha)$
      - Integration can be approximated using the trapezoidal rule
      - But we still need a $cos()$ function!
    ]
  ]
]

#slide[
  = Direct Digital Synthesis

  #toolbox.side-by-side[
    #set text(size: 25pt)
    #item-by-item[
      - Your signal is a shifting phase over time
      - We can keep track the phase in a phase accumulator that goes from zero to $2 pi$ and repeats
      - We can look up the phase in a table and see what the output should be
    ]
  ][
    #set text(size: 20pt)
    ```python
    cos_table = [
      1,  0.92,  0.71,  0.38,
      0, -0.38, -0.71, -0.92,
     -1, -0.92, -0.71, -0.38,
      0,  0.38,  0.71,  0.92,
    ]
    phase_accumulator = 0

    while True:
      output = cos_table[phase_accumulator]
      phase_accumulator += 1
      if phase_accumulator >= 16:
        phase_accumulator = 0
    ```
  ]
]

#slide[
  = Rotating Phasor

  #toolbox.side-by-side[
    #v(1fr)
    #image("images/phasor.png")
    #v(1fr)
  ][
    #set text(size: 20pt)
    #item-by-item[
      - What if we have CPU cycles, but we don't have memory to store a table? 
      - We can track the x and y coordinates of a point rotating around the unit circle
      - $ x = C x - S y \
          y = S x + C y $
      - Rounding errors will affect amplitude and occasionally you need to put it "back on the circle"
    ]
  ]
]

#friendly.last-slide(
  title: [Talk is cheap. Show me a demo!],
  project-url: "https://github.com/OpenRTX/OpenRTX",
  qr-caption: text(font: "Excalifont")[OpenRTX],
  contact-appeal: [Get in touch #emoji.hand.wave],
  // leave out any of the following if they don't apply to you:
  email: "Ryan.Tolboom@njit.edu",
  website: "k2mff.njit.edu"
)
