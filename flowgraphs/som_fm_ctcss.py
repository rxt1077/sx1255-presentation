#!/usr/bin/env python3
# -*- coding: utf-8 -*-

#
# SPDX-License-Identifier: GPL-3.0
#
# GNU Radio Python Flow Graph
# Title: LinHT FM transceiver
# Author: Wojciech SP5WWP
# Copyright: M17 Foundation 2025
# GNU Radio version: 3.10.12.0

from PyQt5 import Qt
from gnuradio import qtgui
from gnuradio import analog
import math
from gnuradio import blocks
from gnuradio import filter
from gnuradio.filter import firdes
from gnuradio import gr
from gnuradio.fft import window
import sys
import signal
from PyQt5 import Qt
from argparse import ArgumentParser
from gnuradio.eng_arg import eng_float, intx
from gnuradio import eng_notation
from gnuradio import zeromq
import numpy as np
import sip
import threading



class som_fm_ctcss(gr.top_block, Qt.QWidget):

    def __init__(self, bw=0, ctcss=0.0, emph=75, iqdc=0, sq_thr=(-50.0)):
        gr.top_block.__init__(self, "LinHT FM transceiver", catch_exceptions=True)
        Qt.QWidget.__init__(self)
        self.setWindowTitle("LinHT FM transceiver")
        qtgui.util.check_set_qss()
        try:
            self.setWindowIcon(Qt.QIcon.fromTheme('gnuradio-grc'))
        except BaseException as exc:
            print(f"Qt GUI: Could not set Icon: {str(exc)}", file=sys.stderr)
        self.top_scroll_layout = Qt.QVBoxLayout()
        self.setLayout(self.top_scroll_layout)
        self.top_scroll = Qt.QScrollArea()
        self.top_scroll.setFrameStyle(Qt.QFrame.NoFrame)
        self.top_scroll_layout.addWidget(self.top_scroll)
        self.top_scroll.setWidgetResizable(True)
        self.top_widget = Qt.QWidget()
        self.top_scroll.setWidget(self.top_widget)
        self.top_layout = Qt.QVBoxLayout(self.top_widget)
        self.top_grid_layout = Qt.QGridLayout()
        self.top_layout.addLayout(self.top_grid_layout)

        self.settings = Qt.QSettings("gnuradio/flowgraphs", "som_fm_ctcss")

        try:
            geometry = self.settings.value("geometry")
            if geometry:
                self.restoreGeometry(geometry)
        except BaseException as exc:
            print(f"Qt GUI: Could not restore geometry: {str(exc)}", file=sys.stderr)
        self.flowgraph_started = threading.Event()

        ##################################################
        # Parameters
        ##################################################
        self.bw = bw
        self.ctcss = ctcss
        self.emph = emph
        self.iqdc = iqdc
        self.sq_thr = sq_thr

        ##################################################
        # Variables
        ##################################################
        self.zmq_len = zmq_len = 2**11
        self.samp_rate = samp_rate = int(125e3)
        self.rru_addr = rru_addr = "192.168.137.191"
        self.freq = freq = 435000000
        self.bytes_per_msg = bytes_per_msg = 5000

        ##################################################
        # Blocks
        ##################################################

        self.zeromq_sub_source_0_0 = zeromq.sub_source(gr.sizeof_short, (int(bytes_per_msg / 2)), "tcp://"+rru_addr+":17017", 100, False, (-1), '', False)
        self.rational_resampler_xxx_1 = filter.rational_resampler_ccc(
                interpolation=32,
                decimation=(int(samp_rate / 1000)),
                taps=[],
                fractional_bw=0)
        self.qtgui_freq_sink_x_0 = qtgui.freq_sink_c(
            2048, #size
            window.WIN_HAMMING, #wintype
            freq, #fc
            samp_rate, #bw
            'Raw Signal', #name
            1,
            None # parent
        )
        self.qtgui_freq_sink_x_0.set_update_time(0.01)
        self.qtgui_freq_sink_x_0.set_y_axis((-100), (-20))
        self.qtgui_freq_sink_x_0.set_y_label('Relative Gain', 'dB')
        self.qtgui_freq_sink_x_0.set_trigger_mode(qtgui.TRIG_MODE_FREE, 0.0, 0, "")
        self.qtgui_freq_sink_x_0.enable_autoscale(True)
        self.qtgui_freq_sink_x_0.enable_grid(True)
        self.qtgui_freq_sink_x_0.set_fft_average(1.0)
        self.qtgui_freq_sink_x_0.enable_axis_labels(True)
        self.qtgui_freq_sink_x_0.enable_control_panel(False)
        self.qtgui_freq_sink_x_0.set_fft_window_normalized(False)

        self.qtgui_freq_sink_x_0.disable_legend()


        labels = ['', '', '', '', '',
            '', '', '', '', '']
        widths = [1, 1, 1, 1, 1,
            1, 1, 1, 1, 1]
        colors = ["blue", "red", "green", "black", "cyan",
            "magenta", "yellow", "dark red", "dark green", "dark blue"]
        alphas = [1.0, 1.0, 1.0, 1.0, 1.0,
            1.0, 1.0, 1.0, 1.0, 1.0]

        for i in range(1):
            if len(labels[i]) == 0:
                self.qtgui_freq_sink_x_0.set_line_label(i, "Data {0}".format(i))
            else:
                self.qtgui_freq_sink_x_0.set_line_label(i, labels[i])
            self.qtgui_freq_sink_x_0.set_line_width(i, widths[i])
            self.qtgui_freq_sink_x_0.set_line_color(i, colors[i])
            self.qtgui_freq_sink_x_0.set_line_alpha(i, alphas[i])

        self._qtgui_freq_sink_x_0_win = sip.wrapinstance(self.qtgui_freq_sink_x_0.qwidget(), Qt.QWidget)
        self.top_layout.addWidget(self._qtgui_freq_sink_x_0_win)
        self.low_pass_filter_0 = filter.fir_filter_ccf(
            1,
            firdes.low_pass(
                1,
                samp_rate,
                (12.5e3*(bw+1)/2.0),
                (12.5e3*(bw+1)/2.0),
                window.WIN_HAMMING,
                6.76))
        self.blocks_wavfile_sink_0 = blocks.wavfile_sink(
            'C:\\Users\\rxt1077\\Desktop\\test.wav',
            1,
            8000,
            blocks.FORMAT_WAV,
            blocks.FORMAT_PCM_16,
            False
            )
        self.blocks_vector_to_stream_0 = blocks.vector_to_stream(gr.sizeof_short*2, (int(bytes_per_msg/4)))
        self.blocks_interleaved_short_to_complex_0 = blocks.interleaved_short_to_complex(True, False,0x8000)
        self.blocks_correctiq_0 = blocks.correctiq()
        self.band_pass_filter_0_0 = filter.fir_filter_fff(
            4,
            firdes.band_pass(
                1,
                32000,
                300,
                3500,
                300,
                window.WIN_HAMMING,
                6.76))
        self.analog_quadrature_demod_cf_0 = analog.quadrature_demod_cf(1)
        self.analog_fm_deemph_0 = analog.fm_deemph(fs=32000, tau=(emph*1e-6))


        ##################################################
        # Connections
        ##################################################
        self.connect((self.analog_fm_deemph_0, 0), (self.band_pass_filter_0_0, 0))
        self.connect((self.analog_quadrature_demod_cf_0, 0), (self.analog_fm_deemph_0, 0))
        self.connect((self.band_pass_filter_0_0, 0), (self.blocks_wavfile_sink_0, 0))
        self.connect((self.blocks_correctiq_0, 0), (self.low_pass_filter_0, 0))
        self.connect((self.blocks_interleaved_short_to_complex_0, 0), (self.blocks_correctiq_0, 0))
        self.connect((self.blocks_interleaved_short_to_complex_0, 0), (self.qtgui_freq_sink_x_0, 0))
        self.connect((self.blocks_vector_to_stream_0, 0), (self.blocks_interleaved_short_to_complex_0, 0))
        self.connect((self.low_pass_filter_0, 0), (self.rational_resampler_xxx_1, 0))
        self.connect((self.rational_resampler_xxx_1, 0), (self.analog_quadrature_demod_cf_0, 0))
        self.connect((self.zeromq_sub_source_0_0, 0), (self.blocks_vector_to_stream_0, 0))


    def closeEvent(self, event):
        self.settings = Qt.QSettings("gnuradio/flowgraphs", "som_fm_ctcss")
        self.settings.setValue("geometry", self.saveGeometry())
        self.stop()
        self.wait()

        event.accept()

    def get_bw(self):
        return self.bw

    def set_bw(self, bw):
        self.bw = bw
        self.low_pass_filter_0.set_taps(firdes.low_pass(1, self.samp_rate, (12.5e3*(self.bw+1)/2.0), (12.5e3*(self.bw+1)/2.0), window.WIN_HAMMING, 6.76))

    def get_ctcss(self):
        return self.ctcss

    def set_ctcss(self, ctcss):
        self.ctcss = ctcss

    def get_emph(self):
        return self.emph

    def set_emph(self, emph):
        self.emph = emph

    def get_iqdc(self):
        return self.iqdc

    def set_iqdc(self, iqdc):
        self.iqdc = iqdc

    def get_sq_thr(self):
        return self.sq_thr

    def set_sq_thr(self, sq_thr):
        self.sq_thr = sq_thr

    def get_zmq_len(self):
        return self.zmq_len

    def set_zmq_len(self, zmq_len):
        self.zmq_len = zmq_len

    def get_samp_rate(self):
        return self.samp_rate

    def set_samp_rate(self, samp_rate):
        self.samp_rate = samp_rate
        self.low_pass_filter_0.set_taps(firdes.low_pass(1, self.samp_rate, (12.5e3*(self.bw+1)/2.0), (12.5e3*(self.bw+1)/2.0), window.WIN_HAMMING, 6.76))
        self.qtgui_freq_sink_x_0.set_frequency_range(self.freq, self.samp_rate)

    def get_rru_addr(self):
        return self.rru_addr

    def set_rru_addr(self, rru_addr):
        self.rru_addr = rru_addr

    def get_freq(self):
        return self.freq

    def set_freq(self, freq):
        self.freq = freq
        self.qtgui_freq_sink_x_0.set_frequency_range(self.freq, self.samp_rate)

    def get_bytes_per_msg(self):
        return self.bytes_per_msg

    def set_bytes_per_msg(self, bytes_per_msg):
        self.bytes_per_msg = bytes_per_msg



def argument_parser():
    parser = ArgumentParser()
    parser.add_argument(
        "-b", "--bw", dest="bw", type=intx, default=0,
        help="Set FM bandwidth [default=%(default)r]")
    parser.add_argument(
        "-t", "--ctcss", dest="ctcss", type=eng_float, default=eng_notation.num_to_str(float(0.0)),
        help="Set CTCSS tone frequency [default=%(default)r]")
    parser.add_argument(
        "-e", "--emph", dest="emph", type=eng_float, default=eng_notation.num_to_str(float(75)),
        help="Set De/preemphasis time constant in microseconds [default=%(default)r]")
    parser.add_argument(
        "-d", "--iqdc", dest="iqdc", type=complex, default=0,
        help="Set IQ DC offset [default=%(default)r]")
    parser.add_argument(
        "-s", "--sq-thr", dest="sq_thr", type=eng_float, default=eng_notation.num_to_str(float((-50.0))),
        help="Set Squelch threshold [default=%(default)r]")
    return parser


def main(top_block_cls=som_fm_ctcss, options=None):
    if options is None:
        options = argument_parser().parse_args()

    qapp = Qt.QApplication(sys.argv)

    tb = top_block_cls(bw=options.bw, ctcss=options.ctcss, emph=options.emph, iqdc=options.iqdc, sq_thr=options.sq_thr)

    tb.start()
    tb.flowgraph_started.set()

    tb.show()

    def sig_handler(sig=None, frame=None):
        tb.stop()
        tb.wait()

        Qt.QApplication.quit()

    signal.signal(signal.SIGINT, sig_handler)
    signal.signal(signal.SIGTERM, sig_handler)

    timer = Qt.QTimer()
    timer.start(500)
    timer.timeout.connect(lambda: None)

    qapp.exec_()

if __name__ == '__main__':
    main()
