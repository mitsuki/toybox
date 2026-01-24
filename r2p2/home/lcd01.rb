
if ARGV.size != 1
    puts "Usage: ./lcd01.rb [LCD type]"
    puts "  LCD type 1: PicoLCD114"
    puts "           2: PicoResTouchLCD28"
    raise "Invalid option."
end

case ARGV[0]
when "1"
    require 'PicoLCD114'
when "2"
    require 'PicoResTouchLCD28'
else
    raise "Invalid LCD type."
end

lcd = Display.new.start.clear.show

buf = Framebuf.new(Display::WIDTH, 1)
w = Display::WIDTH / 3
w.times do |x|
    buf[x        ] = Framebuf::RED
    buf[x + w * 1] = Framebuf::GREEN
    buf[x + w * 2] = Framebuf::BLUE
end
lcd.bitblt(0, 0, Display::WIDTH, Display::HEIGHT, buf, Display::HEIGHT)

Display::HEIGHT.times do |i|
    lcd.draw_pixel(i, i, Framebuf::BLACK)
end


