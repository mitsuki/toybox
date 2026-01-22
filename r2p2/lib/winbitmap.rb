
require 'dword'

class File
    def read_WORD
        self.read(2).WORD
    end
    def read_DWORD
        self.read(4).DWORD
    end
end

class WinBitmap

    def initialize
        @header = {biWidth: 0,  biHeight: 0, biBitCount: 0}
        @format = 0
        @padding = 0
        @file = nil
    end

    def [](key) = @header[key]
    def width = @header[:biWidth]
    def height = @header[:biHeight]
    def bit = @header[:biBitCount]
    def format = @format

    def load_header_from_file(path)
        @file = File.open(path, "r")
        @format                     = 1
        @header[:bfType]            = @file.read(2)
        @header[:bfSize]            = @file.read(4).DWORD
        @header[:bfReserved1]       = @file.read(2)
        @header[:bfReserved2]       = @file.read(2)
        @header[:bfOffBits]         = @file.read(4).DWORD
        raise "This data is not the Windows Bitmap format." if @header[:bfType] != "BM"

        @header[:biSize]            = @file.read(4).DWORD
        @header[:biWidth]           = @file.read(4).DWORD
        @header[:biHeight]          = @file.read(4).DWORD
        @header[:biPlanes]          = @file.read(2).WORD
        @header[:biBitCount]        = @file.read(2).WORD
        @header[:biCompression]     = @file.read(4).DWORD
        @header[:biSizeImage]       = @file.read(4).DWORD
        @header[:biXPelsPerMeter]   = @file.read(4).DWORD
        @header[:biYPelsPerMeter]   = @file.read(4).DWORD
        @header[:biClrUsed]         = @file.read(4).DWORD
        @header[:biClrImportant]    = @file.read(4).DWORD
        raise "Multi-plane bitmap is not supported." if @header[:biPlanes] != 1
        raise "Only 24-bit bitmap is supported." if @header[:biBitCount] != 24
        raise "Compressed bitmap is not supported." if @header[:biCompression] != 0

        if @header[:biSize] > 40
            @format                 = 4
            @header[:biRedMask]     = @file.read(4).DWORD
            @header[:biGreenMask]   = @file.read(4).DWORD
            @header[:biBlueMask]    = @file.read(4).DWORD
            @header[:biAlphaMask]   = @file.read(4).DWORD
            @header[:biCSType]      = @file.read(4).DWORD
            @header[:biEndpoints]   = @file.read(36)
            @header[:biGammaRed]    = @file.read(4)
            @header[:biGammaGreen]  = @file.read(4)
            @header[:biGammaBlue]   = @file.read(4)
        end
        if @header[:biSize] > 108
            @format                 = 5
            @header[:biIntent]      = @file.read(4).DWORD
            @header[:biProfileData] = @file.read(4).DWORD
            @header[:biProfileSize] = @file.read(4).DWORD
            @header[:biReserved]    = @file.read(4).DWORD
        end
        if @header[:biSize] > 124
            @format                 = 999
            @header[:unknownHeader] = @file.read(@header[:biSize] - 124)
        end

        hsize = 14 + @header[:biSize]
        if hsize < @header[:bfOffBits]
            @header[:unknownData]   = @file.read(@header[:bfOffBits] - hsize)
        end

        @padding = (width * 3) % 4
        @padding = 4 - @padding if @padding > 0
        self
    end

    def load_row_from_file
        row = @file.read(width * 3)
        width.times do |i|
            p = i * 3
            yield(i, row[p + 2].ord, row[p + 1].ord, row[p].ord) # i, r, g, b
        end
        @file.read(@padding) if @padding > 0
        self
    end

    def skip_row_from_file(rows)
        @file.seek((width * 3 + @padding) * rows, File::SEEK_CUR)
    end

    def close_file
        @file.close if @file
        @file = nil
    end

end
