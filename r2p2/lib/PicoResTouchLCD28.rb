
require 'ST7789'
require 'RGB565'
require 'display'
require 'pwm'

class Display
    NAME    = "PicoResTouchLCD28"
    WIDTH   = 320
    HEIGHT  = 240
    LEFT    = 0
    TOP     = 0

    attr_reader :ctl, :setting

    def initialize(s = {
            dc: 8, cs: 9, rs: 15, bl: 13,
            clk: 10, oi: 11, io: 12,
            su: :RP2040_SPI1, sf: 10_000_000, sm: 0, s1: 1
        })
        @ctl = ST7789.new(s)
        @bl = PWM.new(s[:bl])
        @setting = s
    end

    def set_backlight(duty, freq)
        @bl.duty(duty)         # unit: %
        @bl.frequency(freq)    # unit: Hz
        self
    end

    def start(duty = 50, freq = 1000)
        @ctl.reset
        set_backlight(duty, freq)
        @ctl.write(0x36, 0xB0)  # Memory Data Access Control
        @ctl.write(0x3A, 0x05)  # Interface Pixel Format - 16bit/pixel
        @ctl.write(0xBB, 0x28)  # VCOM Setting
        @ctl.write(0xC3, 0x0B)  # VRH Set
        @ctl.write(0x21)        # Display Inversion On
        @ctl.write(0x11)        # Sleep Out
        self
    end

    def show(sw = true)
        if sw
            @ctl.write(0x29)    # Display On
        else
            @ctl.write(0x28)    # Display Off
        end
        self
    end

    def bitblt(x, y, width, height, dat = nil, count = 1)
        x1 = x + LEFT
        x2 = x1 + width - 1
        y1 = y + TOP
        y2 = y1 + height - 1
        # Column Address Set
        @ctl.write(0x2A, @ctl.address(x1, x2))
        # Row Address Set
        @ctl.write(0x2B, @ctl.address(y1, y2))
        # Memory Write
        buf = dat ? dat.to_s : nil
        @ctl.write(0x2C, buf, count)
        self
    end

end

