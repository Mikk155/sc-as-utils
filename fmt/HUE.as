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

namespace fmt
{
    /**
    *   @brief Converts between normalized hue values and RGB colors.
    **/
    namespace HUE
    {
        /**
        *   @brief Converts a normalized hue into RGB components.
        *   @param hue Normalized hue in the range [0, 1], where 1 is equivalent to 0.
        *   @param[out] red Red component, in the range [0, 255].
        *   @param[out] green Green component, in the range [0, 255].
        *   @param[out] blue Blue component, in the range [0, 255].
        **/
        void convert( float hue, int&out red, int&out green, int&out blue )
        {
            float r, g, b;
            float S = 1.0f;
            float V = 1.0f;

            int H_i = int( hue * 6.0f );
            float f = hue * 6.0f - H_i;
            float p = V * ( 1.0f - S );
            float q = V * ( 1.0f - f * S );
            float t = V * ( 1.0f - ( 1.0f - f ) * S );

            switch( H_i % 6 )
            {
                case 0: r = V; g = t; b = p; break;
                case 1: r = q; g = V; b = p; break;
                case 2: r = p; g = V; b = t; break;
                case 3: r = p; g = q; b = V; break;
                case 4: r = t; g = p; b = V; break;
                case 5: r = V; g = p; b = q; break;
            }

            red = Math.clamp( 0, 255, int( r * 255.f ) );
            green = Math.clamp( 0, 255, int( g * 255.f ) );
            blue = Math.clamp( 0, 255, int( b * 255.f ) );
        }

        /**
        *   @brief Converts RGB components into a normalized hue.
        *   @param red Red component, in the range [0, 255].
        *   @param green Green component, in the range [0, 255].
        *   @param blue Blue component, in the range [0, 255].
        *   @param[out] hue Normalized hue in the range [0, 1), where 1 is equivalent to 0.
        **/
        void convert( int red, int green, int blue, float&out hue )
        {
            float maxColor = Math.max( Math.max( red, green ), blue );
            float minColor = Math.min( Math.min( red, green ), blue );

            if( maxColor == minColor )
            {
                hue = 0.0f;
            }
            else if( maxColor == red )
            {
                hue = ( green - blue ) / (maxColor - minColor);

                if( green < blue )
                {
                    hue += 6.0f;
                }
            }
            else if( maxColor == green )
            {
                hue = 2.0f + ( blue - red ) / ( maxColor - minColor );
            }
            else
            {
                hue = 4.0f + ( red - green ) / ( maxColor - minColor );
            }

            hue /= 6.0f;

            if( hue < 0.0f )
                hue += 1.0f;
        }

        /**
        *   @brief Converts a normalized hue into an RGB component array.
        *   @param hue Normalized hue in the range [0, 1], where 1 is equivalent to 0.
        *   @return An array containing the red, green, and blue components.
        **/
        int[] to_list( float hue )
        {
            int[] list(3);
            convert( hue, list[0], list[1], list[2] );
            return list;
        }

        /**
        *   @brief Converts a normalized hue into an opaque RGBA color.
        *   @param hue Normalized hue in the range [0, 1], where 1 is equivalent to 0.
        *   @return The corresponding RGB color with alpha set to 255.
        **/
        RGBA to_RGBA( float hue )
        {
            RGBA rgb;
            rgb.a = 255;
            convert( hue, rgb.r, rgb.g, rgb.b );
            return rgb;
        }

        /**
        *   @brief Converts an RGBA color into a normalized hue.
        *   @param rgb Color whose RGB components are converted; alpha is ignored.
        *   @return Normalized hue in the range [0, 1), or 0 for a grayscale color.
        **/
        float from_RGBA( RGBA rgb )
        {
            float value;
            convert( rgb.r, rgb.g, rgb.b, value );
            return value;
        }
    }
}
