
require 'ST7789'
require 'RGB565'
require 'pwm'

class PicoLCD114
    WIDTH   = 240
    HEIGHT  = 135
    LEFT    = 40
    TOP     = 53

    attr_reader :ctl, :setting

    def initialize(s = {
            dc: 8, cs: 9, rs: 12, bl: 13,
            clk: 10, oi: 11, io: 0,
            su: :RP2040_SPI1, sf: 10_000_000, sm: 0, s1: 1
        })
        @ctl = ST7789.new(s)
        @bl = PWM.new(s[:bl])
        @setting = s
        @btn_u = GPIO.new(2,  GPIO::IN)
        @btn_d = GPIO.new(18, GPIO::IN)
        @btn_l = GPIO.new(16, GPIO::IN)
        @btn_r = GPIO.new(20, GPIO::IN)
        @btn_c = GPIO.new(3,  GPIO::IN)
        @btn_a = GPIO.new(15, GPIO::IN)
        @btn_b = GPIO.new(17, GPIO::IN)
    end

    def set_backlight(duty, freq)
        @bl.duty(duty)         # unit: %
        @bl.frequency(freq)    # unit: Hz
        self
    end

    def start(duty = 50, freq = 1000)
        @ctl.reset
        set_backlight(duty, freq)
        @ctl.write(0x36, 0x70)  # Memory Data Access Control
        @ctl.write(0x3A, 0x05)  # Interface Pixel Format - 16bit/pixel
        @ctl.write(0xBB, 0x19)  # VCOM Setting
        @ctl.write(0xC3, 0x12)  # VRH Set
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

    def address(p1, p2)
        [p1.H, p1.L, p2.H, p2.L]
    end

    def bitblt(x, y, width, height, dat = nil, count = 1)
        x1 = x + LEFT
        x2 = x1 + width - 1
        if block_given?
            (0 ... height).each do |r|
                y1 = y + TOP + r
                y2 = y1
                # Column Address Set
                @ctl.write(0x2A, address(x1, x2))
                # Row Address Set
                @ctl.write(0x2B, address(y1, y2))
                # Memory Write
                buf = yield(r)
                @ctl.write(0x2C, buf.to_s)
            end
        else
            y1 = y + TOP
            y2 = y1 + height - 1
            # Column Address Set
            @ctl.write(0x2A, address(x1, x2))
            # Row Address Set
            @ctl.write(0x2B, address(y1, y2))
            # Memory Write
            buf = dat ? dat.to_s : nil
            @ctl.write(0x2C, buf, count)
        end
        self
    end

    def clear(color = Framebuf::WHITE)
        bitblt(0, 0, WIDTH, HEIGHT, Framebuf.new(WIDTH, 1, color), HEIGHT)
        self
    end

    def set_pixel(x, y, color)
        bitblt(x, y, 1, 1, Framebuf.new(1, 1, color))
        self
    end

end

