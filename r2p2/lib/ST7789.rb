
require 'spi'

class ST7789

    def initialize(s)
        @dc = GPIO.new(s[:dc], GPIO::OUT)
        @cs = GPIO.new(s[:cs], GPIO::OUT)
        @rs = GPIO.new(s[:rs], GPIO::OUT)
        @spi = SPI.new(
            unit: s[:su],
            frequency: s[:sf],
            sck_pin: s[:clk],
            cipo_pin: s[:io],
            copi_pin: s[:oi],
            cs_pin: s[:cs],
            mode: s[:sm],
            first_bit: s[:s1])
    end

    def reset
        @rs.write(1)
        @rs.write(0)
        @rs.write(1)

        @cs.write(1)
        @dc.write(1)
        self
    end

    def write(cmd, dat = nil, count = 1)
        @dc.write(0)
        @cs.write(0)
        @spi.write(cmd)
        @cs.write(1)
        if dat
            @dc.write(1)
            @cs.write(0)
            count.times do @spi.write(dat) end
            @cs.write(1)
        end
        @dc.write(1)
        self
    end

    def read(cmd, size = 1) # is not tested
        @dc.write(0)
        @cs.write(0)
        @spi.write(cmd)
        dat = @spi.read(size).bytes
        @cs.write(1)
        @dc.write(1)
        dat
    end
    
    def address(p1, p2)
        [p1.H, p1.L, p2.H, p2.L]
    end

end


