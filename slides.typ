#import "@preview/zap:0.5.0"
#import "@preview/polylux:0.4.0": *
#import "@preview/friendly-polylux:0.1.0" as friendly
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import friendly: titled-block

#show: friendly.setup.with(
  short-title: [SX1255],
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
  title: [The SX1255: A Low-Cost UHF SDR for Digital Communications],
  speaker: [Ryan Tolboom (N2BP)],
  conference: [Utah Digital Communications Conference],
  speaker-website: "using.tech",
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
      - Avid Open Source Contributor (WSJT-X, Meshtastic, AIOC, K3NG Keyer, OpenRTX?)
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

#slide[
  = What is the SX1255?

  #toolbox.side-by-side[
    #align(center, image(height: 70%, "images/sx1255-chip.png"))
  ][
    #set text(size: 25pt)
    #set list(spacing: 1.20em)
    #item-by-item[
      - Software Defined Radio (SDR): RF front-end for LoRa
      - Available from DigiKey and Mouser for \$13
      - 70cm band coverage (and then some, 400-510Mhz)
      - Rx and Tx, half or full-duplex
      - 500Khz bandwidth
    ]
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

#dsp-fundamentals("images/short.jpg", [
  - We need a better way to capture phase
  - "But I've used PSK31 and that works over an audio channel!"
  - Ever tap an FM discriminator to avoid preemphasis? Like that, but more!
])

#slide[
  = And now...

  #align(center, image("images/back.jpg", height: 75%))
]

#slide[
  = What does it do?

  #align(center, grid(columns: 2, gutter: 1em,
    uncover("3-", zap.circuit({
      import zap: *

      wstub((0, 0), label: "IQ Input")
      dac("dac", (4, 0), (0, 0), height: 2, width: 3)
      wire((4, 0), (5, 0))
      antenna("rx", (5, 0), scale: 2.0)
    })),
    uncover("2-", zap.circuit({
      import zap: *

      antenna("rx", (0, 0), scale: 2.0)
      adc("adc", (5, 0), (1, 0), height: 2, width: 3)
      wire((0, 0), (1, 0))
      estub((5, 0), label: "IQ Output")
    })),
  ))

  #item-by-item[
    - Remember: 70cm band, BW up to 500Khz
    - ADC for Rx signals: Gives a stream of IQ samples 
    - DAC for Tx signals: Takes a stream of IQ samples
  ]
]

// diagram of a delta sigma modulator
#let delta-sigma = zap.circuit({
  import zap: *

  let one-bit-DAC((x, y)) = {
    draw.line((x, y), (x, y + 2))
    draw.line((x, y + 2), (x - 2, y + 2))
    draw.line((x - 2, y + 2), (x - 3, y + 1))
    draw.line((x - 3, y + 1), (x - 2, y))
    draw.line((x - 2, y), (x, y))
    draw.line((x - 1, y + 0.6), (x - 1, y + 0.2))
    draw.line((x - 1.2, y + 0.2), (x - 0.8, y + 0.2))
    draw.circle((x - 1, y + 0.6), radius: 4pt, fill: white)
    draw.line((x - 1, y + 1.4), (x - 1, y + 1.8))
    draw.line((x - 1.2, y + 1.8), (x - 0.8, y + 1.8))
    draw.circle((x - 1, y + 1.4), radius: 4pt, fill: white)
    draw.line((x - 3, y + 1), (x - 2, y + 1))
    draw.line((x - 2, y + 1), (x - 1.1, y + 1.4), mark: (end: ">"), fill: black)
  }

  wstub((0.1, 4.5), label: text(size: 16pt)[*Analog In*])

  // difference amplifier
  draw.content((0.8, 5.5), text(size: 14pt)[Diff Amp])
  opamp("diff", (1, 4), variant: "ieee", invert: true)

  // x_1
  wire((1, 4), (4, 4))
  draw.content((3, 4.6), text(size: 20pt)[*x#sub[1]*])

  // integrator
  draw.line((4,3), (4,5))
  draw.line((4,5), (6,4))
  draw.line((6,4), (4,3))
  draw.content((4.5,3.85), $integral$)

  // x_2
  wire((6,4), (9, 4))
  draw.content((7, 4.6), text(size: 20pt)[*x#sub[2]*])

  // comparator
  draw.content((9.2, 5), text(size: 14pt)[Comparator])
  opamp("comp", (9, 3.5), variant: "ieee", invert: true)
  draw.content((9, 2), text(size: 14pt)[1-Bit ADC])
  ground("comp-gnd", (7, 3))
  wire((7,3), (9, 3))	

  // 1-Bit DAC
  one-bit-DAC((6, 0))
  draw.content((4.5, -0.5), text(size: 14pt)[1-Bit DAC (switch)])

  wire((9.8, 3.5), (11, 3.5))
  estub((11, 3.5), label: text(size: 16pt)[*Digital Out*])

  wire((11, 3.5), (11, 1))
  wire((11, 1), (6, 1))
  wire((3, 1), (-0.5, 1))

  // x_3
  draw.content((1.5, 1.5), text(size: 20pt)[*x#sub[3]*])
  wire((-0.5, 1), (-0.5, 3.5))
  wire((-0.5, 3.5), (0.1, 3.5))
})

#slide[
  = How does it work?

  #grid(columns: 2, align(center, [
    $Delta Sigma$ Modulator
    #scale(75%, delta-sigma)
  ]),[
    #set text(size: 15pt)
    #one-by-one[
      #align(center, [Analog In = 1V])
      #table(columns: 5,
        [*Time*], [*x#sub[1]*], [*x#sub[2]*], [*Out*], [*x#sub[3]*],
        [0],      [0],          [0],          [0],     [-1],
        [1],      [2],          [0+2],        [1],     [1],
        [2],      [0],          [0+2+0],      [1],     [1],
        [3],      [0],          [0+2+0+0],    [1],     [1],
      )
    ][
      #align(center, [Analog In = -1V])
      #table(columns: 5,
        [*Time*], [*x#sub[1]*], [*x#sub[2]*], [*Out*], [*x#sub[3]*],
        [0],      [0],          [0],          [0],     [-1],
        [1],      [-2],         [0-2],        [0],     [-1],
        [2],      [0],          [0-2+0],      [0],     [-1],
        [3],      [0],          [0-2+0+0],    [0],     [-1],
      )
    ]
  ])
]

#slide[
  = How does it work?

  #grid(columns: 2, align(center, [
    $Delta Sigma$ Modulator
    #scale(75%, delta-sigma)
  ]),[
    #set text(size: 15pt)
    #one-by-one[
      Analog In = 0V
      #table(columns: 5,
        [*Time*], [*x#sub[1]*], [*x#sub[2]*], [*Out*], [*x#sub[3]*],
        [0],      [0],          [0],          [0],     [-1],
        [1],      [1],          [0+1],        [1],     [1],
        [2],      [-1],         [0+1-1],      [0],     [-1],
        [3],      [1],          [0+1-1+1],    [1],     [1],
      )
    ][
      Analog In = 0.5V
      #table(columns: 5,
        [*Time*], [*x#sub[1]*], [*x#sub[2]*],            [*Out*], [*x#sub[3]*],
        [0],      [0],          [0],                     [0],     [-1],
        [1],      [1.5],        [0+1.5],                 [1],     [1],
        [2],      [-0.5],       [0+1.5-0.5],             [1],     [1],
        [3],      [-0.5],       [0+1.5-0.5-0.5],         [1],     [1],
        [4],      [-0.5],       [0+1.5-0.5-0.5-0.5],     [0],     [-1],
        [5],      [1.5],        [0+1.5-0.5-0.5-0.5+1.5], [1],     [1],
      )
    ]
  ])
]
#slide[
  = How does it work?

  #item-by-item([
    - A $Delta Sigma$ ADC will deliver a stream of bits expressing the input voltage
    - Filtered and decimated you get actual samples
    - Quantization error is "shaped" to the higher frequencies
    - You have a sample rate in the ADC and a data rate for outgoing IQ samples
    - The SX1255 has two $Delta Sigma$ ADCs running at 32-36.9Mhz
  ])
]

#slide[
  = How does it work?

  #align(center, image(width: 40%, "images/sx1255-hat.png"))

  #set text(size: 22pt)
  #item-by-item([
    - Sound device via an #link("https://www.nxp.com/docs/en/user-manual/UM11732.pdf")[(I)nter-(I)tegrated Circuit Sound (I#super[2]S)] connection
    - Device Tree Overlay is needed: #link("https://github.com/AkiyukiOkayasu/RaspberryPi_I2S_Slave")[RaspberryPi_I2S_Slave], #link("https://github.com/tejeez/sxxcvr/blob/main/dts/sx1255_raspberrypi.dts")[sxxcvr]
    - _I_ samples on one channel, _Q_ on the other
    - Configuration is via SPI from userspace: #link("https://github.com/M17-Project/LinHT-utils/tree/main/sx1255")[sx1255-spi.c] or #link("https://github.com/rxt1077/sx1255-utils")[sx1255-utils]
  ])
]

#slide[
  = How does it work?

  #toolbox.side-by-side(
    align(center, diagram(
      spacing: 2em,
      node-shape: rect,
      node-stroke: 1pt,
      node-corner-radius: 5pt,
      node-inset: 8pt,
      node((0, 0), [GNURadio], fill: accent1, name: <gnuradio>),
      edge(<gnuradio>, <sx1255-zmq>, "<|-|>", shift: 2em, label-sep: 0em, text(size: 20pt)[Tx: ZMQ SUB]),
      edge(<gnuradio>, <sx1255-zmq>, "<|-|>", shift: 0.5em, label-sep: -4.5em, text(size: 20pt)[Rx: ZMQ PUB]),
      node((0, 1), [sx1255-zmq], fill: accent2, name: <sx1255-zmq>),
      edge(<sx1255-zmq>, <rpi>, "<|-|>", shift: 1.25em, label-sep: 0em, text(size: 20pt)[ALSA]),
      edge(<sx1255-zmq>, <rpi>, "<|-|>", shift: -1.25em, label-sep: 0.01em, text(size: 20pt)[spidev]),
      node((0, 2), [Raspberry Pi], fill: accent3, name: <rpi>), 
      edge(<rpi>, <sx1255>, "<|-|>", shift: 1.25em, label-sep: -1.25em, text(size: 20pt)[I#super[2]S]),
      edge(<rpi>, <sx1255>, "<|-|>", shift: -1.25em, label-sep: 0.01em, text(size: 20pt)[SPI]),
      node((0, 3), [SX1255 HAT], fill: accent4, name: <sx1255>),
    )),
    item-by-item[
      - Using a sound device helps with the realtime issues
      - GNURadio has support for ZMQ pub/sub sinks/sources
      - Works with a \$15 RPI Zero 2W
    ]
  )
]

#slide[
  = Why is it unique?

  #set text(size: 20pt)
  #grid(columns: (1fr, 1fr, 1fr, 1fr), gutter: 10pt, align: center)[
    *HackRF One* \
    \$400 \
    1Mhz - 6Ghz \
    Rx/Tx Simplex
    #image(width: 50%, "images/hackrf1.jpg")
  ][
    *ADALM-PLUTO* \
    \$230 \
    325Mhz - 3.8Ghz \
    Rx/Tx Full Duplex
    #image(width: 50%, "images/adalm-pluto.jpg")
  ][
    *USRP B205mini-i* \ 
    \$1,644 \
    70Mhz - 6Ghz \
    Rx/Tx Full Duplex
    #image(width: 50%, "images/b205.png")
  ][
    *RTL-SDR* \
    \$40 \
    25Mhz - 1.8Ghz \
    _Rx only_
    #image(width: 50%, "images/rtl-sdr.jpg")
  ]

  Differences:
  #grid(columns: (1fr, 1fr, 1fr), gutter: 10pt, align: center,
    uncover("1-")[*Cost*],
    uncover("2-")[*Rx/Tx Full Duplex*],
    uncover("3-")[*Availability*],
  )
]

#slide[
  = Why is it unique?

  #set text(size: 18pt)
  #grid(columns: (1fr, 1fr, 1fr), gutter: 5pt, align: center)[
    *ADF7021* \
    \$5 \
    80Mhz to 650MHz \
    2FSK, 3FSK, 4FSK, MSK \
    #image(width: 50%, "images/adf7021.jpg")
  ][
    *CC1200* \
    \$5 \
    164-190, 410-417, 820-950Mhz \
    2(G)FSK, 4(G)FSK, MSK, OOK \
    #image(width: 50%, "images/cc1200.jpg")
  ][
    *Ebyte E04* \
    \$8 \
    433Mhz to 470Mhz \
    2(G)FSK, 4(G)FSK, OOK, ASK
    #image(width: 50%, "images/ebyte.jpg")
  ]

  Differences:
  #grid(columns: (1fr, 1fr, 1fr), gutter: 10pt, align: center,
    uncover("1-")[*Modulation (Keying)*],
    uncover("2-")[*Interface Serial vs I#super[2]S*],
    uncover("3-")[*Cost?*],
  )
]

#slide[
  = Who is using it?

  #toolbox.side-by-side[
    #grid(columns: 2, gutter: 10pt,
      align(horizon)[
        #image("images/sxceiver.jpg")
        #image("images/sx1255-hat.png")
      ], image("images/linht.jpg"),
    )
  ][
    #set text(size: 20pt)
    #item-by-item[
      - #link("https://sxceiver.com", [0H2EAT SXceiver: Full duplex SDR transceiver for Raspberry Pi])
      - #link("https://m17project.org/sx1255-rpi-shield", [M17 SX1255 RPi shield: Raspberry Pi Zero shield with the SX1255 RF transceiver chip. A truly all-mode hotspot with full IQ modulation/demodulation])
      - #link("https://m17project.org/linht-hw", [M17 LinHT: Open-source hardware, Linux-based, SDR handheld transceiver])
    ]
  ]
]

#friendly.last-slide(
  title: [Talk is cheap. Show me a demo!],
  project-url: "https://github.com/rxt1077/sx1255-utils",
  qr-caption: text(font: "Excalifont")[sx1255-utils],
  contact-appeal: [Get in touch #emoji.hand.wave],
  // leave out any of the following if they don't apply to you:
  email: "Ryan.Tolboom@njit.edu",
  website: "k2mff.njit.edu"
)
