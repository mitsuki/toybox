
require 'dword'

class Framebuf # RGB565 type
    BLACK   = 0x0000
    BLUE    = 0x001F
    RED     = 0xF800
    MAGENTA = RED | BLUE
    GREEN   = 0x07E0
    CYAN    = GREEN | BLUE
    YELLOW  = RED | GREEN
    WHITE   = 0xFFFF

    def self.RGB(r, g, b)
        ((r & 0xF8) << 8) | ((g & 0xFC) << 3) | ((b & 0xF8) >> 3)
    end

    attr_reader :size, :width, :height

    def initialize(width, height, color = BLACK)
        @width = width
        @height = height
        @size = width * height
        @buf = (color.H.chr + color.L.chr) * @size
    end

    def []=(x, color)
        p = x * 2
        @buf[p    ] = color.H.chr
        @buf[p + 1] = color.L.chr
        self
    end

    def set_pixel(x, y, color)
        p = y * 2 * width + x * 2
        @buf[p    ] = color.H.chr
        @buf[p + 1] = color.L.chr
        self
    end

    def fill(color)
        @size.times do |x| set(x, color) end
        self
    end

    def to_s
        @buf
    end
end
