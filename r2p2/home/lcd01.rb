
require 'PicoLCD114'

lcd = PicoLCD114.new.start.clear.show

buf = Framebuf.new(PicoLCD114::WIDTH, 1)
(0 ... 80).each do |x|
    buf[x      ] = Framebuf::RED
    buf[x + 80 ] = Framebuf::GREEN
    buf[x + 160] = Framebuf::BLUE
end
lcd.bitblt(0, 0, PicoLCD114::WIDTH, PicoLCD114::HEIGHT) do buf end

(0 ... PicoLCD114::HEIGHT).each do |i|
    lcd.set_pixel(i, i, Framebuf::BLACK)
end


