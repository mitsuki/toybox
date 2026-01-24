
class FontFactory
    attr_reader :width, :height, :weight, :color
    def initialize(width, height, weight, color)
        @width = width
        @height = height
        @weight = weight
        @color = color
    end
    def seg7(uu, ul, ur, cc, dl, dr, dd, width = @width, height = @height, weight = @weight, color = @color)
        b = Framebuf.new(width, height)
        b.set_rect_fill(weight        , 0                      , width - 1 - weight, weight - 1         , color) if uu > 0
        b.set_rect_fill(0             , weight                 , weight - 1        , height/2 - weight/2, color) if ul > 0
        b.set_rect_fill(width - weight, weight                 , width - 1         , height/2 - weight/2, color) if ur > 0
        b.set_rect_fill(weight        , height/2 - weight/2 + 1, width - 1 - weight, height/2 + weight/2, color) if cc > 0
        b.set_rect_fill(0             , height/2 + weight/2 + 1, weight - 1        , height - 1 - weight, color) if dl > 0
        b.set_rect_fill(width - weight, height/2 + weight/2 + 1, width - 1         , height - 1 - weight, color) if dr > 0
        b.set_rect_fill(weight        , height - weight        , width - 1 - weight, height - 1         , color) if dd > 0
        b
    end
    def colon(width = @width, height = @height, weight = @weight, color = @color)
        b = Framebuf.new(width, height)
        b.set_rect_fill(width/2 - weight/2, height/4   - weight/2, width/2 + weight/2 - 1, height/4    + weight/2 - 1, color)
        b.set_rect_fill(width/2 - weight/2, height/4*3 - weight/2, width/2 + weight/2 - 1, height/4*3  + weight/2 - 1, color)
        b
    end
    def period(width = @width, height = @height, weight = @weight, color = @color)
        b = Framebuf.new(width, height)
        b.set_rect_fill(width/2 - weight/2, height - weight, width/2 + weight/2 - 1, height - 1, color)
        b
    end
    def space(width = @width, height = @height, weight = @weight, color = @color)
        b = Framebuf.new(width, height)
    end
    def custom(width = @width, height = @height, weight = @weight, color = @color)
        b = Framebuf.new(width, height)
        yield b
        b
    end
end
