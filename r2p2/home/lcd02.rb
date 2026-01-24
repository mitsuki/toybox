

if ARGV.size != 1
    puts "Usage: ./lcd02.rb [LCD type]"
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
require 'terminus'

lcd = Display.new.start.clear.show

txt = "Displayed on #{Display::NAME}"
t = Terminus._8x16(txt)
x = 0
y = 0
width = Display::WIDTH
height = Display::HEIGHT
fore_color = Framebuf::BLACK
back_color = Framebuf::WHITE
cur_x = x
cur_y = y
remain_w = width
remain_h = height
char_height = t[0]
whole_width = t[1]
buf = nil
t[2].size.times do |i|
    char_width = t[2][i]
    gryph = t[3][i]
    buf = Framebuf.new(char_width, char_height) unless buf
    #puts "#{txt[i]} #{cur_x},#{cur_y} #{char_width},#{char_height} #{remain_w},#{remain_h}"
    if remain_w < char_width
        cur_x = x
        cur_y += char_height
        remain_w = width
        remain_h -= char_height
    end
    break if remain_h < char_height
    i = 0
    char_height.times do |row|
        char_width.times do |col|
            c = (gryph[row] & (1 << (char_width - col - 1))) == 0 ? back_color : fore_color
            buf[i] = c
            i += 1
        end
    end
    lcd.bitblt(cur_x, cur_y, char_width, char_height, buf)
    cur_x += char_width
    remain_w -= char_width
end

puts("done.")

