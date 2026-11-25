namespace fmt
{
    uint16 FixedUnsigned16( float value, float scale )
    {
/*
        int output;

        if( output < 0x0000 )
            output = 0x0000;

        if( output > 0xFFFF )
            output = 0xFFFF;

        return uint16( output );
*/
        return uint16( Math.clamp( 0x0000, 0xFFFF, int( value * scale ) ) );
    }
}
