
class Display

    def clear(color = Framebuf::WHITE)
        bitblt(0, 0, WIDTH, HEIGHT, Framebuf.new(WIDTH, 1, color), HEIGHT)
        self
    end

    def draw_pixel(x, y, color)
        bitblt(x, y, 1, 1, Framebuf.new(1, 1, color))
        self
    end

end
