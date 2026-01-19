# AS Radio

Advanced radio communication system with PMA Voice integration, restricted frequencies, and real-time active user tracking.

## Features

- 🎙️ **PMA Voice Integration** - Seamless voice communication across radio frequencies
- 🔒 **Restricted Frequencies** - Job-locked frequency ranges for emergency services
- 👥 **Active Users List** - Real-time display of users on your frequency (center-right panel)
- 🎚️ **Volume Control** - Independent radio volume adjustment
- ⚡ **Quick Access Channels** - One-click connection to common frequencies
- 🎨 **Modern UI** - Beautiful, responsive interface with smooth animations
- 📱 **Inventory Integration** - Requires radio item from ox_inventory

## Dependencies

- [as-core](https://github.com/yourusername/as-core) - AS Framework core
- [pma-voice](https://github.com/AvarianKnight/pma-voice) - Voice communication system
- [ox_lib](https://github.com/overextended/ox_lib) - Library for notifications and context
- [ox_inventory](https://github.com/overextended/ox_inventory) - Radio item requirement

## Installation

1. Ensure you have all dependencies installed
2. Clone or download `as-radio` to your resources folder
3. Add the radio item to `ox_inventory/data/items.lua`:

```lua
['radio'] = {
    label = 'Radio',
    weight = 220,
    stack = false,
    close = true,
    description = 'Portable radio for communication',
    client = {
        export = 'as-radio.UseRadio'
    }
}
```

4. Add to your `server.cfg` (order matters):

```cfg
ensure pma-voice
ensure as-core
ensure ox_lib
ensure ox_inventory
ensure as-radio
```

5. Configure frequency restrictions in `shared/config.lua` (optional)
6. Restart your server

## Frequency Ranges

| Range | Access | Description |
|-------|--------|-------------|
| **100.0 - 199.9** | Police, Sheriff | Law enforcement only |
| **200.0 - 299.9** | EMS, Ambulance | Emergency medical services |
| **300.0 - 399.9** | Mechanic | Mechanic services |
| **400.0 - 499.9** | Taxi | Taxi and transportation |
| **1.0 - 99.9** | Public | Open to all players |

## Configuration

Edit `shared/config.lua` to customize:

```lua
Config.RadioItem = 'radio' -- Item required to use radio
Config.RadioKey = 'Z' -- Key to open radio
Config.DefaultVolume = 50 -- Default volume (0-100)

-- Restricted frequency ranges
Config.RestrictedFrequencies = {
    { min = 100.0, max = 199.9, jobs = {'police', 'sheriff'} },
    { min = 200.0, max = 299.9, jobs = {'ambulance', 'ems'} },
    { min = 300.0, max = 399.9, jobs = {'mechanic'} },
    { min = 400.0, max = 499.9, jobs = {'taxi'} },
}

-- Public frequency range
Config.PublicFrequencyRange = {
    min = 1.0,
    max = 99.9
}
```

## Usage

### Opening the Radio
- Press **Z** (or configured key) to open the radio interface
- You must have a `radio` item in your inventory

### Connecting to a Frequency
1. Enter a frequency between **1.0** and **999.9**
2. Click **CONNECT** button
3. Or use quick access buttons for common frequencies

### Talking on Radio
- Use your **PMA Voice push-to-talk key** while connected
- All players on the same frequency will hear you
- Radio plays click sounds when transmitting

### Volume Control
- Adjust the volume slider (0-100%)
- Volume is independent from game volume
- Changes apply immediately

### Active Users
- View active users on your frequency in the center-right panel
- Displays user name and job
- Updates automatically when users join/leave

### Disconnecting
- Click the **DISCONNECT** button
- Close the radio interface with **ESC** or **X** button

## Exports

### Client Exports

```lua
-- Check if player is currently on radio
local isOn = exports['as-radio']:IsRadioOn()

-- Get current radio frequency
local frequency = exports['as-radio']:GetRadioChannel()

-- Force leave radio
exports['as-radio']:LeaveRadio()

-- Use radio (for inventory integration)
exports('UseRadio', function(data, slot)
    -- Triggered when using radio item
end)
```

## Events

### Client Events

```lua
-- Force open radio
TriggerEvent('as-radio:client:openRadio')

-- Leave radio channel
TriggerEvent('as-radio:client:leaveChannel')
```

### Server Events

```lua
-- Get users on a frequency
local users = lib.callback.await('as-radio:server:getChannelUsers', false, frequency)
-- Returns: { {id = 1, name = "John Doe", job = "police"}, ... }
```

## PMA Voice Integration

The radio system integrates with PMA Voice using the following:

- **setRadioChannel(frequency)** - Connects to voice channel
- **setRadioVolume(volume)** - Sets voice volume (0.0-1.0)
- **removePlayerFromRadio()** - Disconnects from voice channel

Voice is automatically handled when connecting/disconnecting from frequencies.

## Features in Detail

### Job-Based Frequency Restrictions
- Frequencies are validated server-side
- Players without required job receive error notification
- Configurable per frequency range

### Active Users Tracking
- Real-time synchronization of connected users
- Shows player name and job title
- Automatically updates when users join/leave
- Displays on center-right panel when connected

### Animations & Effects
- Radio animation when talking (cellphone animation)
- Click sounds on connect/disconnect
- Status indicator (online/offline)
- Smooth UI transitions

### Automatic Cleanup
- Players automatically disconnected on resource stop
- Radio state cleared on player drop
- Prevents orphaned connections

## Troubleshooting

### Radio won't open
- Ensure you have a `radio` item in your inventory
- Check that `as-radio` is started after `as-core` and `pma-voice`
- Verify keybind isn't conflicting (default: Z)

### Can't connect to frequency
- Check if frequency is restricted to a specific job
- Ensure frequency is within valid range (1.0 - 999.9)
- Verify you have the required job for restricted frequencies

### Voice not working
- Ensure PMA Voice is properly installed and configured
- Check that your PMA Voice push-to-talk key is set
- Verify `pma-voice` starts before `as-radio`

### Active users not showing
- Ensure you're connected to a frequency
- Check that other players are also connected to the same frequency
- Verify server callbacks are working (`ox_lib` required)

## Preview

See `html/preview.html` for a visual preview of the radio system features and interface.

## License

This resource is part of the AS Framework.

## Support

For support, please open an issue on the GitHub repository or contact the AS Framework development team.

---

**AS Radio** - Professional radio communication for FiveM roleplay servers
