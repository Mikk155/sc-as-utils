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

namespace Player
{
    /**
     * Estimate the one-way network latency for a player in seconds.
     *
     * The estimate uses half of the round-trip ping reported by the engine.
     *
     * @param player Player whose ping is used for the estimate.
     * @return Estimated one-way latency in seconds, or 0 if player is null.
     */
    float ClientPrediction( CBasePlayer@ player )
    {
        if( player is null )
            return 0.0f;

        int ping = 0;
        int packetLoss = 0;
        g_EngineFuncs.GetPlayerStats( player.edict(), ping, packetLoss );

        return ping / 2000.0f;
    }

    /**
     * Add the estimated one-way latency to a base value.
     *
     * @param player Player whose ping is used for the estimate.
     * @param value Base value to compensate, in seconds.
     * @return The base value plus the estimated one-way latency.
     */
    float ClientPrediction( CBasePlayer@ player, float value )
    {
        return ClientPrediction( player, value, 1.0f );
    }

    /**
     * Add a scaled estimate of the one-way latency to a base value.
     *
     * @param player Player whose ping is used for the estimate.
     * @param value Base value to compensate, in seconds.
     * @param latencyScale Multiplier applied to the estimated latency.
     * @return The base value plus the scaled estimated one-way latency.
     */
    float ClientPrediction( CBasePlayer@ player, float value, float latencyScale )
    {
        return value + ClientPrediction( player ) * latencyScale;
    }
}
