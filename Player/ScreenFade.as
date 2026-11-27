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

namespace FFADE
{
    /**
     * @brief Combines fade-in and fade-out behavior.
     *
     * The fade-out duration is taken from the third duration value.
     */
    const uint16 FFADE_INOUT = ( FFADE::FFADE_STAYOUT * 2 );
    /**
     * @brief Prevents another fade from overriding this one unless it has a higher priority.
     */
    const uint16 FFADE_INMUTABLE = ( FFADE_INOUT * 2 );
    /**
     * @brief Queues the fade until the current fade finishes.
     *
     * If the active fade is immutable, its priority is compared with
     * @ref Player::ScreenFade::Priority. A higher or equal priority level fade plays immediately instead of being queued.
     */
    const uint16 FFADE_QUEUE = ( FFADE_INMUTABLE * 2 );
    /**
     * @brief Scales from the primary color to the secondary color during fade-in.
     */
    const uint16 FFADE_SCALE = ( FFADE_QUEUE * 2 );
    /**
     * @brief Merges this fade's color with the currently active fade, if any.
     */
    const uint16 FFADE_MERGE = ( FFADE_SCALE * 2 );
}

namespace Player
{
    /**
     * @brief Utilities and state for player screen fades.
     */
    namespace ScreenFade
    {
        /** @brief Timer used to process active and queued fades. */
        CScheduledFunction@ m_Think;

        /** @brief Active fade by player entity index. */
        dictionary m_CurrentFading;

        /**
         * @brief Gets the active fade for a player entity index.
         * @param id Player entity index represented as text.
         * @return Active fade, or null when no fade is active.
         */
        ScreenFade@ GetPlayerFade( const string&in id )
        {
            ScreenFade@ effect;

            if( m_CurrentFading.get( id, @effect ) && effect !is null )
            {
                return effect;
            }

            return null;
        }

        /**
         * @brief Gets the active fade for a player.
         * @param player Player whose active fade is requested.
         * @return Active fade, or null when no fade is active.
         */
        ScreenFade@ GetPlayerFade( CBasePlayer@ player )
        {
            return GetPlayerFade( string( player.entindex() ) );
        }

        /** @brief Queued fades by player entity index. */
        dictionary m_QueuedFading;

        /**
         * @brief Gets or creates a player's fade queue.
         * @param player Player whose fade queue is requested.
         * @return Fade queue for the player.
         */
        array<ScreenFade@>@ GetPlayerFadeQueue( CBasePlayer@ player )
        {
            array<ScreenFade@>@ fades;

            string id = string( player.entindex() );

            if( !m_QueuedFading.get( id, @fades ) || fades is null )
            {
                @fades = {};
                @m_QueuedFading[ id ] = fades;
            }

            return fades;
        }

        /**
        /**
         * @brief Creates a new ScreenFade instance.
         * @return A new unconfigured ScreenFade.
         *
         * This helper avoids AngelScript confusion between the namespace name and the class name.
         * Reason: No matching signatures to 'Player::ScreenFade()'
         */
        ScreenFade@ Create()
        {
            return ScreenFade();
        }
    }

    /**
     * @brief Configurable screen fade that can target one or more players.
     */
    class ScreenFade
    {
        ScreenFade()
        {
        }

        ~ScreenFade()
        {
        }

        /**
         * @brief Copies this fade and clears its target player list.
         * @return A copy of the fade configuration without target handles.
         */
        ScreenFade Copy()
        {
            ScreenFade copy = this;
            @copy.m_players = null;
            return copy;
        }

        /** @brief Handles for the players targeted by this fade. */
        array<EHandle>@ m_players = {};

        /**
         * @brief Set single player target.
         *
         * This method can be called multiple times to add more players.
         * @param player Player to add as a target.
         */
        ScreenFade@ SetPlayer( CBasePlayer@ player )
        {
            this.m_players.insertLast( EHandle( player ) );
            return this;
        }

        /**
         * @brief Set multiple target players.
         * @param players Players to add as targets.
         */
        ScreenFade@ SetPlayers( array<CBasePlayer@>&in players )
        {
            const uint length = players.length();

            for( uint ui = 0; ui < length; ui++ )
            {
                this.m_players.insertLast( EHandle( players[ui] ) );
            }
            return this;
        }

        /**
         * @brief Set all players.
         */
        ScreenFade@ SetAllPlayers()
        {
            for( int i = 1; i <= g_Engine.maxClients; i++ )
            {
                auto@ player = g_PlayerFuncs.FindPlayerByIndex(i);

                if( player !is null )
                {
                    this.m_players.insertLast( EHandle(player) );
                }
            }
            return this;
        }

        /** @brief Active @ref FFADE flags. */
        int flags;

        /**
         * @brief Adds an enum fade flag.
         * @param flag Fade flag to add.
         */
        ScreenFade@ SetFlag( FFADE flag )
        {
            this.flags |= int( flag );
            return this;
        }

        /**
         * @brief Adds one or more numeric fade flags.
         * @param flag Fade flags to add using a bitwise OR.
         */
        ScreenFade@ SetFlag( int flag )
        {
            this.flags |= flag;
            return this;
        }

        /** @brief Fade-in, hold, fade-out, and start time values. */
        float[] m_duration(4);

        /** @brief Fade-in duration in seconds. */
        float get_FadeInTime() property
        {
            return this.m_duration[0];
        }

        /** @brief Hold duration in seconds. */
        float get_FadeHoldTime() property
        {
            return this.m_duration[1];
        }

        /** @brief Fade-out duration in seconds (Only FFADE_INOUT). */
        float get_FadeOutTime() property
        {
            return this.m_duration[2];
        }

        /**
         * @brief Absolute engine time when the fade started, or 0 if it has not been sent.
         */
        float get_FadeStartTime() property
        {
            return this.m_duration[3];
        }

        /**
         * @brief Is this fade sent with @ref FFADE::FFADE_STAYOUT?
         */
        bool get_IsStayOut() property
        {
            return ( this.FadeDuration == -1 );
        }

        /**
         * @brief Total duration time, or -1 for a @ref FFADE::FFADE_STAYOUT fade.
         */
        float get_FadeDuration() property
        {
            if( ( this.flags & FFADE::FFADE_STAYOUT ) != 0 )
                return -1;

            float time = this.FadeInTime + this.FadeHoldTime;

            if( ( this.flags & FFADE::FFADE_INOUT ) != 0 )
                time += this.FadeOutTime;

            return time;
        }

        /**
         * @brief Absolute engine time when the fade should end, or -1 for a @ref FFADE::FFADE_STAYOUT fade.
         */
        float get_FadeEndTime() property
        {
            if( ( this.flags & FFADE::FFADE_STAYOUT ) != 0 )
                return -1;

            return this.FadeStartTime + this.FadeDuration;
        }

        /** @brief Number of network messages sent for this fade. */
        int SentTimes = 0;

        /**
         * @brief Whether this fade has been sent at least once.
         */
        bool get_Sent() property
        {
            return ( this.SentTimes > 0 );
        }

        /**
         * @brief Sets fade durations.
         * @param fadein Fade-in duration in seconds.
         * @param fadehold Hold duration in seconds. Defaults to 0.
         * @param fadeout Fade-out duration in seconds (Only for @ref FFADE::FFADE_INOUT). Defaults to 0.
         */
        ScreenFade@ SetDuration( float fadein, float fadehold = 0.0f, float fadeout = 0.0f )
        {
            this.m_duration[0] = fadein;
            this.m_duration[1] = fadehold;
            this.m_duration[2] = fadeout;
            return this;
        }

        /** @brief Primary red, green, blue, and alpha components. */
        uint8[] m_colour(4);
        /** @brief Secondary red, green, blue, and alpha components. */
        uint8[] m_colour2(4);

        /** @brief Primary red component. */
        const uint8 get_Red() property
        {
            return this.m_colour[0];
        }
        /** @brief Primary green component. */
        const uint8 get_Green() property
        {
            return this.m_colour[1];
        }
        /** @brief Primary blue component. */
        const uint8 get_Blue() property
        {
            return this.m_colour[2];
        }
        /** @brief Primary alpha component. */
        const uint8 get_Alpha() property
        {
            return this.m_colour[3];
        }
        /** @brief Secondary red component. */
        const uint8 get_Red2() property
        {
            return this.m_colour2[0];
        }
        /** @brief Secondary green component. */
        const uint8 get_Green2() property
        {
            return this.m_colour2[1];
        }
        /** @brief Secondary blue component. */
        const uint8 get_Blue2() property
        {
            return this.m_colour2[2];
        }
        /** @brief Secondary alpha component. */
        const uint8 get_Alpha2() property
        {
            return this.m_colour2[3];
        }

        /**
         * @brief Copies up to four color components into an output array.
         * @param input Source RGBA components.
         * @param output Destination component array.
         */
        ScreenFade@ SetColor( uint8[]&in input, uint8[]&out output )
        {
            output.resize(4);

            const uint length = input.length();

            for( uint ui = 0; ui < 4 && ui < length; ui++ )
            {
                output[ui] = input[ui];
            }

            return this;
        }

        /**
         * @brief Sets the primary RGBA color.
         * @param rgba Primary RGBA color.
         */
        ScreenFade@ SetColor( const RGBA&in rgba )
        {
            return this.SetColor( { rgba.r, rgba.g, rgba.b, rgba.a }, this.m_colour );
        }

        /**
         * @brief Sets the secondary RGBA color.
         * @param rgba Secondary RGBA color.
         */
        ScreenFade@ SetColour2( const RGBA&in rgba )
        {
            return this.SetColor( { rgba.r, rgba.g, rgba.b, rgba.a }, this.m_colour2 );
        }

        /**
         * @brief Sets the primary RGB color.
         * @param rgb Primary RGB color.
         * @param a Alpha component. Defaults to 255.
         */
        ScreenFade@ SetColor( const Vector&in rgb, uint8 a = 255 )
        {
            return this.SetColor( { int(rgb[0]), int(rgb[1]), int(rgb[2]), a }, this.m_colour );
        }

        /**
         * @brief Sets the secondary RGB color.
         * @param rgb Secondary RGB color.
         * @param a Alpha component. Defaults to 255.
         */
        ScreenFade@ SetColour2( const Vector&in rgb, uint8 a = 255 )
        {
            return this.SetColor( { int(rgb[0]), int(rgb[1]), int(rgb[2]), a }, this.m_colour2 );
        }

        /**
         * @brief Sets the primary RGBA components.
         * @param r Red component. Defaults to 0.
         * @param g Green component. Defaults to 0.
         * @param b Blue component. Defaults to 0.
         * @param a Alpha component. Defaults to 255.
         */
        ScreenFade@ SetColor( uint8 r = 0, uint8 g = 0, uint8 b = 0, uint8 a = 255 )
        {
            return this.SetColor( { r, g, b, a }, this.m_colour );
        }

        /**
         * @brief Sets the secondary RGBA components.
         * @param r Red component. Defaults to 0.
         * @param g Green component. Defaults to 0.
         * @param b Blue component. Defaults to 0.
         * @param a Alpha component. Defaults to 255.
         */
        ScreenFade@ SetColour2( uint8 r = 0, uint8 g = 0, uint8 b = 0, uint8 a = 255 )
        {
            return this.SetColor( { r, g, b, a }, this.m_colour2 );
        }

        /**
         * @brief Sets the primary RGBA components from an array.
         * @param rgba Source component array.
         */
        ScreenFade@ SetColor( uint8[] rgba )
        {
            return this.SetColor( rgba, this.m_colour );
        }

        /**
         * @brief Sets the secondary RGBA components from an array.
         * @param rgba Source component array.
         */
        ScreenFade@ SetColour2( uint8[] rgba )
        {
            return this.SetColor( rgba, this.m_colour2 );
        }

        /**
         * @brief Priority used to override immutable fades.
         */
        int Priority;

        /**
         * @brief Sets the fade priority.
         * @param priority Priority used against immutable and queued fades.
         */
        ScreenFade@ SetPriority( int priority )
        {
            this.Priority = priority;
            return this;
        }

        /**
         * @brief Sends this fade to all configured target players.
         *
         * Invalid targets are removed. A queued fade waits until the active fade
         * finishes unless it has enough priority to replace it.
         */
        void Send()
        {
            const uint length = this.m_players.length();

            for( uint ui = length; ui > 0; )
            {
                CBasePlayer@ player;
                EHandle handle = this.m_players[--ui];

                if( !handle.IsValid() || ( @player = cast<CBasePlayer@>( handle.GetEntity() ) ) is null )
                {
                    this.m_players.removeAt( ui );
                    continue;
                }

                string id = string( player.entindex() );

                ScreenFade@ effect = ScreenFade::GetPlayerFade( id );

                if( effect !is null )
                {
                    if( ( this.flags & FFADE::FFADE_QUEUE ) != 0 )
                    {
                        array<ScreenFade@>@ fades = ScreenFade::GetPlayerFadeQueue( player );

                        // Queue fade if no priority.
                        if( this.Priority < effect.Priority )
                        {
                            // Let multiple instances as may be intentional by the scripter.
                            // if( fades.findByRef( this ) < 0 )
                            fades.insertLast( this );
                            continue;
                        }
                    }

                    if( ( effect.flags & FFADE::FFADE_INMUTABLE ) != 0 )
                    {
                        // Only a strictly higher-priority fade may replace an immutable fade.
                        if( effect.Priority > this.Priority )
                        {
                            continue;
                        }
                    }
                }

                ScreenFade::m_CurrentFading[ id ] = this.Copy();
            }

            // Start timer if needed.
            if( ScreenFade::m_Think is null )
            {
                @ScreenFade::m_Think = g_Scheduler.SetInterval( "__Player_ScreenFade_Loop__", 0.1f, g_Scheduler.REPEAT_INFINITE_TIMES );
            }
        }

        /**
         * @brief Sends a ScreenFade network message with explicit RGBA values.
         * @param player Target player.
         * @param fadeInTime Fade-in duration in seconds.
         * @param holdTime Hold duration in seconds.
         * @param red Red component.
         * @param green Green component.
         * @param blue Blue component.
         * @param alpha Alpha component.
         * @param flags Network fade flags.
         */
        void Network( CBasePlayer@ player, float fadeInTime, float holdTime, uint8 red, uint8 green, uint8 blue, uint8 alpha, int flags )
        {
            if( !this.Sent )
            {
                this.m_duration[3] = g_Engine.time;
            }

            this.SentTimes++;

            NetworkMessage m( MSG_ONE, NetworkMessages::ScreenFade, player.edict() );
                m.WriteShort( uint16( Math.clamp( 0x0000, 0xFFFF, int( ( fadeInTime * ( 1 << 12 ) ) ) ) ) ); // FixedUnsigned16
                m.WriteShort( uint16( Math.clamp( 0x0000, 0xFFFF, int( ( holdTime * ( 1 << 12 ) ) ) ) ) ); // FixedUnsigned16
                m.WriteShort( ( flags & ( FFADE::FFADE_OUT | FFADE::FFADE_MODULATE | FFADE::FFADE_STAYOUT ) ) );
                m.WriteByte( red );
                m.WriteByte( green );
                m.WriteByte( blue );
                m.WriteByte( alpha );
            m.End();
        }

        /**
         * @brief Sends a ScreenFade network message using this fade's RGBA values.
         * @param player Target player.
         * @param fadeInTime Fade-in duration in seconds.
         * @param holdTime Hold duration in seconds.
         * @param flags Network fade flags.
         */
        void Network( CBasePlayer@ player, float fadeInTime, float holdTime, int flags )
        {
            this.Network( player, fadeInTime, holdTime, this.Red, this.Green, this.Blue, this.Alpha, flags );
        }

        /**
         * @brief Sends a ScreenFade network message using this fade's duration and RGBA values.
         * @param player Target player.
         * @param fadeInTime Fade-in duration in seconds.
         * @param holdTime Hold duration in seconds.
         */
        void Network( CBasePlayer@ player, float fadeInTime, float holdTime )
        {
            this.Network( player, fadeInTime, holdTime, this.Red, this.Green, this.Blue, this.Alpha, this.flags );
        }
    }
}

// MESSY CODE AHEAD!
void __Player_ScreenFade_Loop__()
{
    // If we got no fades then stop schedule.
    if( Player::ScreenFade::m_CurrentFading.getSize() == 0 )
    {
        g_Scheduler.RemoveTimer( Player::ScreenFade::m_Think );
        @Player::ScreenFade::m_Think = null;
        return;
    }

    for( int i = 1; i <= g_Engine.maxClients; i++ )
    {
        string id = string(i);
        CBasePlayer@ player = g_PlayerFuncs.FindPlayerByIndex(i);

        if( player is null || !player.IsConnected() )
        {
            Player::ScreenFade::m_CurrentFading.delete(id);
            continue;
        }

        Player::ScreenFade@ effect = Player::ScreenFade::GetPlayerFade( id );

        if( effect !is null && effect.Sent )
        {
            if( effect.IsStayOut ) // FFADE_STAYOUT
            {
                array<Player::ScreenFade@>@ fades = Player::ScreenFade::GetPlayerFadeQueue( player );

                if( fades !is null && fades.length() > 0 )
                {
                    Player::ScreenFade@ fnext = fades[0];

                    if( fnext !is null && fnext.Priority >= effect.Priority )
                    {
                        @effect = null;
                    }
                }
            }
            else if( g_Engine.time > effect.FadeEndTime )
            {
                @effect = null;
                Player::ScreenFade::m_CurrentFading.delete(id);
            }
        }

        if( effect is null )
        {
            array<Player::ScreenFade@>@ fades = Player::ScreenFade::GetPlayerFadeQueue( player );

            if( fades is null || fades.length() <= 0 )
                continue;

            Player::ScreenFade copy = fades[0].Copy();
            fades.removeAt(0);
            Player::ScreenFade::m_CurrentFading[ id ] = copy;
            @effect = Player::ScreenFade::GetPlayerFade( id );
        }

        if( effect is null )
            continue;

        if( ( effect.flags & FFADE::FFADE_INOUT ) != 0 )
        {
            switch( effect.SentTimes )
            {
                case 0:
                {
                    effect.flags |= FFADE::FFADE_OUT;
                    effect.Network( player, effect.FadeInTime, effect.FadeHoldTime );
                    continue;
                }
                case 1:
                {
                    // Div hold time if given for a better transition.
                    float holdTime = ( holdTime > 0.0f ? ( effect.FadeHoldTime / 2 ) : effect.FadeHoldTime );

                    if( g_Engine.time >= ( effect.FadeStartTime + effect.FadeInTime + holdTime ) )
                    {
                        effect.flags &= ~FFADE::FFADE_OUT;
                        effect.Network( player, effect.FadeOutTime, holdTime );
                    }
                    continue;
                }
                default:
                {
                    continue;
                }
            }
        }

        if( effect.Sent )
        {
            continue;
        }

        effect.Network( player, effect.FadeInTime, effect.FadeHoldTime );
    }
}
