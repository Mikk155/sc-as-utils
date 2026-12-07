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

#include "HueColor"

class ColorMap
{
    HueColor Top;
    HueColor Bottom;

    HueColor& FromBottom( int colormap )
    {
        this.Bottom = float( float( uint8( ( colormap & 0xFF00 ) >> 8 ) ) / 255.0f );
        return this.Bottom;
    }

    HueColor& FromTop( int colormap )
    {
        this.Top = float( float( uint8( colormap & 0x00FF ) ) / 255.0f );
        return this.Top;
    }

    int ToColormap() const
    {
        return int( int( this.Bottom.Color * 255.0f ) << 8 ) | int( this.Top.Color * 255.0f );
    }

    int opConv() const
    {
        return this.ToColormap();
    }

    ColorMap() {}

    void opAssign( ColorMap&in colormap )
    {
        this.Top = colormap.Top;
        this.Bottom = colormap.Bottom;
    }

    void opAssign( int colormap )
    {
        this.FromBottom( colormap );
        this.FromTop( colormap );
    }

    ColorMap( int colormap )
    {
        this.opAssign( colormap );
    }

    void opAssign( entvars_t@ pev )
    {
        this.opAssign( pev.colormap );
    }

    ColorMap( entvars_t@ pev )
    {
        this.opAssign( pev );
    }

    void opAssign( CBaseEntity@ entity )
    {
        this.opAssign( entity.pev );
    }

    ColorMap( CBaseEntity@ entity )
    {
        this.opAssign( entity );
    }
}
