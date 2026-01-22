
require 'PicoLCD114'
require 'winbitmap'

if ARGV.size == 0
    puts "Usage: ./lcd03.rb [bmpfile]"
    exit
end
bmp = WinBitmap.new.load_header_from_file(ARGV[0])
puts "Width: #{bmp.width}"
puts "Height: #{bmp.height}"
puts "Format: #{bmp.format}"

lcd = PicoLCD114.new.start.clear.show
buf = Framebuf.new(PicoLCD114::WIDTH, 1)

bmp.skip_row_from_file(bmp.height - PicoLCD114::HEIGHT) if bmp.height > PicoLCD114::HEIGHT
PicoLCD114::HEIGHT.times do |h|
    puts "Processsing line #{h}"
    bmp.load_row_from_file do |i, r, g, b|
        buf[i] = Framebuf.RGB(r, g, b) if i < PicoLCD114::WIDTH
    end
    lcd.bitblt(0, PicoLCD114::HEIGHT - h - 1, PicoLCD114::WIDTH, 1, buf)
end
bmp.close_file

puts "done."

