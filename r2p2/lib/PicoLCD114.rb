
require 'gpio'
require 'spi'
require 'pwm'

class PicoLCD114
    WIDTH   = 240
    HEIGHT  = 135

    DC = 8
    CS = 9
    SCK = 10
    MOSI = 11
    RST = 12
    BL = 13

    GREEN = 0x001F
    RED   = 0x07E0
    BLUE  = 0xF800
    WHITE = 0xFFFF

    def dc(v) = @dc.write(v)
    def cs(v) = @cs.write(v)
    def rst(v) = @rst.write(v)

    def write_cmd(cmd)
        cs(1) ; dc(0) ; cs(0)
        @spi.write(cmd)
        cs(1)
    end

    def write_data(dat, count = 1)
        cs(1) ; dc(1) ; cs(0)
        count.times do @spi.write(dat) end
        cs(1)
    end

    def initialize(duty = 50, freq = 1000)
        @dc = GPIO.new(DC,  GPIO::OUT)
        @cs = GPIO.new(CS,  GPIO::OUT)
        @rst = GPIO.new(RST, GPIO::OUT)

        rst(1) ; rst(0) ; rst(1)

        @spi = SPI.new(
            unit: :RP2040_SPI1,
            frequency: 10_000_000,
            sck_pin: SCK,
            cipo_pin: 0,
            copi_pin: MOSI,
            cs_pin: CS,
            mode: 0,
            first_bit: 1)

        cs(1) ; dc(1)

        @pwm = PWM.new(BL)
        @pwm.duty(duty)
        @pwm.frequency(freq)

        write_cmd(0x36)     # Memory Data Access Control
        write_data(0x70)
        write_cmd(0x3A)     # Interface Pixel Format (16bit/pixel)
        write_data(0x05) 
        write_cmd(0xB2)     # Porch Setting
        write_data([0x0C, 0x0C, 0x00, 0x33, 0x33])
        write_cmd(0xB7)     # Gate Control
        write_data(0x35)
        write_cmd(0xBB)     # VCOM Setting
        write_data(0x19)
        write_cmd(0xC0)     # LCM Control
        write_data(0x2C)
        write_cmd(0xC2)     # VDV and VRH Command Enable
        write_data([0x01, 0xFF])
        write_cmd(0xC3)     # VRHS
        write_data(0x12) 
        write_cmd(0xC4)     # VDV Set
        write_data(0x20)
        write_cmd(0xC6)     # Frame Rate Control in Normal Mode
        write_data(0x0F)
        write_cmd(0xD0)     # Power Control 1
        write_data([0xA4, 0xA1])
        write_cmd(0x21)     # Display Inversion On 
        write_cmd(0x11)     # Sleep Out
        write_cmd(0x29)     # Display On
    end

    def show(dat, count = 1)
        write_cmd(0x2A)     # Column Address Set
        write_data([0x00, 0x28, 0x01, 0x17])
        write_cmd(0x2B)     # Row Address Set
        write_data([0x00, 0x35, 0x00, 0xBB])
        write_cmd(0x2C)     # Memory Write
        write_data(dat, count)
    end
end
