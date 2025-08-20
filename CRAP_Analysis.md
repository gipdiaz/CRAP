# CRAP Addon - Codebase Analysis

## General Information
**CRAP** (Compact Raid and Party) is an addon for World of Warcraft 1.12 that replaces the default party and raid frames with a more compact group frame.

- **Author**: luskanek
- **Version**: GIT
- **Interface**: 11200 (WoW 1.12)
- **Optional Dependencies**: Clique

## Project Structure

```
CRAP/
├── core.lua           # Main addon logic
├── options.lua        # Configuration system and slash commands
├── scripts.lua        # Event handlers for frames
├── CRAP.toc          # Addon descriptor
├── GroupFrame.xml    # Main group frame definition
├── Templates.xml     # Member frame templates
├── plugins/
│   └── clique.lua    # Clique addon integration
├── libs/
│   ├── libpredict.lua # Heal prediction
│   ├── librange.lua   # Range detection
│   ├── libspell.lua   # Spell information
│   └── libtipscan.lua # Tooltip scanner
└── assets/           # Textures and graphics
    ├── RaidFrame-Fill.tga
    ├── RaidFrame-Highlight.tga
    └── RaidFrame-Debuff*.tga
```

## Detected Functional Requirements

### 1. Default Frame Replacement
**Requirement**: The addon must hide WoW's default party frames and show its own compact frame.

**Implementation**:
- `core.lua:14-21`: Hides and unregisters events from original party frames
```lua
for i = 1, MAX_PARTY_MEMBERS do
    local frame = getglobal('PartyMemberFrame' .. i)
    if frame then
        frame:Hide()
        frame:UnregisterAllEvents()
        frame.Show = function() return end
    end
end
```

### 2. Party and Raid Support
**Requirement**: Must work for both 5-person parties and raids up to 40 people.

**Implementation**:
- `core.lua:61-84`: Raid logic using `RAID_SUBGROUP_LISTS`
- `core.lua:85-104`: Party logic using `GetNumPartyMembers()`
- `GroupFrame.xml:8-294`: Definition of 40 member frames (GroupFrameMemberFrame1-40)

### 3. Customizable Configuration
**Requirement**: Allow customization of colors, sizes, position, and layout.

**Implementation**:
- `options.lua:3-23`: Default configuration
- `options.lua:54-102`: `/crap` command with subcommands
- Saved variables: `CRAP_Cache`, `CRAP_Config`

**Available options**:
- `BORDER_COLOR`: Border color (RGBA)
- `CLASS_COLORS`: Use class colors
- `GROUP_HEADERS`: Show group headers
- `GROUP_LAYOUT`: Horizontal vs vertical layout
- `GROUP_POSITION`: Frame position
- `MANA_ONLY`: Only show mana (hide energy/rage)
- `UNIT_SIZE`: Size of each member frame
- `UPPERCASE_NAMES`: Names in uppercase

### 4. Member Status Information
**Requirement**: Show health, mana/energy/rage, buffs, debuffs, and status (offline/dead).

**Implementation**:
- `core.lua:222-233`: Health updates (`UpdateMemberHealth`)
- `core.lua:259-264`: Power updates (`UpdateMemberPower`)
- `core.lua:180-220`: Aura management (`UpdateMemberAuras`)
- `Templates.xml:26-48`: StatusBars for health and power
- `Templates.xml:49-70`: Aura buttons (4 buffs maximum)
- `Templates.xml:74-81`: Debuff indicator

### 5. Heal Prediction
**Requirement**: Show incoming heals before they complete.

**Implementation**:
- `libs/libpredict.lua`: Complete prediction library
- `core.lua:235-257`: Incoming heal visualization (`UpdateMemberIncomingHeal`)
- `Templates.xml:33-36`: Incoming heal bar

**libpredict features**:
- Cache of heal amounts per spell
- Cast start/stop detection
- Prayer of Healing support (area heal)
- Delay and interruption handling

### 6. Range Detection
**Requirement**: Visually indicate if members are within spell range.

**Implementation**:
- `libs/librange.lua`: Range detection system
- `scripts.lua:116-122`: Alpha application based on range
- Uses 40-yard spells specific to each class
- Avoids conflicts with combat and other activities

### 7. Frame Interaction
**Requirement**: Left-click to target, right-click for context menu, informative tooltips.

**Implementation**:
- `scripts.lua:91-107`: Click handlers
- `scripts.lua:59-63`: Tooltips on hover
- `scripts.lua:132-148`: Aura tooltips and clicks
- Support for targeting and party menus

### 8. Drag and Resize
**Requirement**: Ability to move and resize frame in configuration mode.

**Implementation**:
- `scripts.lua:4-19`: Drag & drop with Shift+drag for resize
- `scripts.lua:34-56`: Dynamic size calculations
- `options.lua:64-86`: Edit mode toggle with `/crap`

### 9. Clique Integration
**Requirement**: Support for click-casting using the Clique addon.

**Implementation**:
- `plugins/clique.lua`: Complete Clique plugin
- Registers additional clicks (middle, button4, button5)
- OnClick event hook for integration

### 10. Library System
**Requirement**: Advanced functionality through reusable libraries.

**Implementation**:
- `libs/libspell.lua`: Detailed spell information
- `libs/libtipscan.lua`: Universal tooltip scanner
- All libraries are from pfUI (Shagu's framework)

## System Events

### Main Events (core.lua)
- `PLAYER_ENTERING_WORLD`: Initialization
- `PARTY_MEMBERS_CHANGED`: Party changes
- `RAID_ROSTER_UPDATE`: Raid changes
- `PARTY_LEADER_CHANGED`: Leadership changes

### Member Events (scripts.lua)
- `UNIT_AURA`: Buff/debuff updates
- `UNIT_DISPLAYPOWER`: Power type changes
- `UNIT_HEALTH`: Health changes
- `UNIT_ENERGY/MANA/RAGE`: Resource changes

### Prediction Events (libpredict.lua)
- `CHAT_MSG_SPELL_SELF_BUFF`: Completed heal detection
- `SPELLCAST_START/STOP/FAILED/INTERRUPTED/DELAYED`: Cast control

## Technical Architecture

### Design Pattern
- **Modular**: Clear separation between core, UI, options, and libraries
- **Event-driven**: Extensive use of WoW's event system
- **Template-based**: XML templates for UI consistency
- **Plugin-ready**: Extensible architecture for plugins

### State Management
- Persistent configuration in `CRAP_Config` (per character)
- Data cache in `CRAP_Cache` (per character)
- Temporary state in local variables and frames

### Optimizations
- Caching of spell and range information
- Update throttling (OnUpdate with intervals)
- Lazy loading of expensive data
- Tooltip scanner reuse

## Identified Extension Points

### 1. New Status Indicators
- **Location**: `core.lua:UpdateMember`
- **Possibility**: Add threat, PvP, AFK indicators, etc.

### 2. More Configuration Options
- **Location**: `options.lua:options`
- **Possibility**: Transparency, animations, buff filters

### 3. Additional Layouts
- **Location**: `core.lua:35-39` and `GroupFrame.xml`
- **Possibility**: Circular layouts, role-based, etc.

### 4. Integration with Other Addons
- **Location**: `plugins/`
- **Possibility**: Plugins for other click-casting or UI addons

### 5. Additional Member Information
- **Location**: `Templates.xml:GroupMemberFrameTemplate`
- **Possibility**: Show class, level, zone, etc.

## Future Development Considerations

### Compatibility
- Code is specifically designed for WoW 1.12
- Uses APIs and events specific to Vanilla
- Libraries are from pfUI, community maintained

### Performance
- Addon handles up to 40 members simultaneously
- Uses throttling and caching to optimize performance
- Avoids unnecessary updates through flags

### Extensibility
- Modular architecture allows adding functionality
- Well-defined plugin system
- XML templates facilitate UI modifications

### Validation and Testing

#### ✅ **Syntax Validation with Lua**
For future features, use this command to validate syntax:
```powershell
# Validate syntax without execution (avoids WoW function errors)
lua -e "local f, err = loadfile('file.lua'); if f then print('✅ Syntax OK') else print('❌ Error:', err) end"
```

#### ⚠️ **IMPORTANT: WoW Functions**
- **DO NOT validate WoW-specific functions** like `CreateFrame`, `UnitIsPartyLeader`, `GetRaidRosterInfo`, etc.
- These functions DO NOT exist in standard Lua and will cause runtime errors
- Errors like `attempt to call global 'CreateFrame' (a nil value)` are **NORMAL** and **EXPECTED**
- Only validate **Lua syntax**, not WoW functionality

#### 🎯 **Recommended Validation Method**
1. **Syntax**: Use `loadfile()` to verify Lua syntax
2. **Functionality**: Only test in WoW client (in-game)
3. **Structure**: Verify functions and calls are in correct locations

#### 📝 **Checklist for New Features**
- [ ] Lua syntax validated with `loadfile()`
- [ ] Functions added to correct files
- [ ] Events registered if necessary
- [ ] XML templates updated if UI required
- [ ] Calls to new functions added in appropriate places
- [ ] Documentation updated

This analysis provides a solid foundation for understanding and extending the CRAP addon, identifying both current functionality and improvement opportunities.