/**
*   MIT License
*
*   Copyright (c) 2026 Mikk155
*
*   Permission is hereby granted, free of charge, to any person obtaining a copy
*   of this software and associated documentation files (the "Software"), to deal
*   in the Software without restriction, including without limitation the rights
*   to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
*   copies of the Software, and to permit persons to whom the Software is
*   furnished to do so, subject to the following conditions:
*
*   The above copyright notice and this permission notice shall be included in all
*   copies or substantial portions of the Software.
*
*   THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
*   IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
*   FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
*   AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
*   LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
*   OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
*   SOFTWARE.
**/

#include "hue"

class HueColor
{
    float Color;

    HueColor() {}

    HueColor( float color )
    {
        this.Color = color;
    }

    void opAssign( float color )
    {
        this.Color = color;
    }

    void opAssign( RGBA color )
    {
        fmt::hue::convert( color.r, color.g, color.b, this.Color );
    }

    void opAssign( HueColor& color )
    {
        this.Color = color.Color;
    }

    void opAssign( int[] color )
    {
        fmt::hue::convert( color[0], color[1], color[2], this.Color );
    }

    void opAssign( uint8[] color )
    {
        fmt::hue::convert( color[0], color[1], color[2], this.Color );
    }

    RGBA ToRGBA() const
    {
        RGBA color;
        fmt::hue::convert( this.Color, color.r, color.g, color.b );
        return color;
    }

    uint8[] ToList() const
    {
        uint8[] color(3);
        fmt::hue::convert( this.Color, color[0], color[1], color[2] );
        return color;
    }
}
