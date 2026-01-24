
if ARGV.size != 2
    puts "Usage: ./lcd03.rb [LCD type] [bmpfile]"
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
require 'winbitmap'

bmp = WinBitmap.new.load_header_from_file(ARGV[1])
puts "Width: #{bmp.width}"
puts "Height: #{bmp.height}"
puts "Format: #{bmp.format}"

width  = bmp.width  > Display::WIDTH  ? Display::WIDTH  : bmp.width
height = bmp.height > Display::HEIGHT ? Display::HEIGHT : bmp.height

lcd = Display.new.start.clear.show
buf = Framebuf.new(width, 1)

bmp.skip_row_from_file(bmp.height - height) if bmp.height > Display::HEIGHT
height.times do |h|
    bmp.load_row_from_file do |i, r, g, b|
        buf[i] = Framebuf.RGB(r, g, b) if i < width
    end
    lcd.bitblt(0, height - h - 1, width, 1, buf)
end
bmp.close_file

puts "done."

