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
