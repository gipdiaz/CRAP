# CRAP Addon - Análisis de Codebase

## Información General
**CRAP** (Compact Raid and Party) es un addon para World of Warcraft 1.12 que reemplaza los marcos de party y raid por defecto con un marco de grupo más compacto.

- **Autor**: luskanek
- **Versión**: GIT
- **Interface**: 11200 (WoW 1.12)
- **Dependencias Opcionales**: Clique

## Estructura del Proyecto

```
CRAP/
├── core.lua           # Lógica principal del addon
├── options.lua        # Sistema de configuración y comandos slash
├── scripts.lua        # Handlers de eventos para marcos
├── CRAP.toc          # Descriptor del addon
├── GroupFrame.xml    # Definición del marco principal de grupo
├── Templates.xml     # Templates para marcos de miembros
├── plugins/
│   └── clique.lua    # Integración con el addon Clique
├── libs/
│   ├── libpredict.lua # Predicción de heals
│   ├── librange.lua   # Detección de rango
│   ├── libspell.lua   # Información de hechizos
│   └── libtipscan.lua # Scanner de tooltips
└── assets/           # Texturas y gráficos
    ├── RaidFrame-Fill.tga
    ├── RaidFrame-Highlight.tga
    └── RaidFrame-Debuff*.tga
```

## Requerimientos Funcionales Detectados

### 1. Reemplazo de Marcos por Defecto
**Requerimiento**: El addon debe ocultar los marcos de party por defecto de WoW y mostrar su propio marco compacto.

**Implementación**:
- `core.lua:14-21`: Oculta y desregistra eventos de los marcos de party originales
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

### 2. Soporte para Party y Raid
**Requerimiento**: Debe funcionar tanto en grupos de 5 personas (party) como en raids de hasta 40 personas.

**Implementación**:
- `core.lua:61-84`: Lógica para raids usando `RAID_SUBGROUP_LISTS`
- `core.lua:85-104`: Lógica para party usando `GetNumPartyMembers()`
- `GroupFrame.xml:8-294`: Definición de 40 marcos de miembros (GroupFrameMemberFrame1-40)

### 3. Configuración Personalizable
**Requerimiento**: Permitir personalización de colores, tamaños, posición y layout.

**Implementación**:
- `options.lua:3-23`: Configuración por defecto
- `options.lua:54-102`: Comando `/crap` con subcomandos
- Variables guardadas: `CRAP_Cache`, `CRAP_Config`

**Opciones disponibles**:
- `BORDER_COLOR`: Color del borde (RGBA)
- `CLASS_COLORS`: Usar colores de clase
- `GROUP_HEADERS`: Mostrar headers de grupo
- `GROUP_LAYOUT`: Layout horizontal vs vertical
- `GROUP_POSITION`: Posición del marco
- `MANA_ONLY`: Solo mostrar mana (ocultar energy/rage)
- `UNIT_SIZE`: Tamaño de cada marco de miembro
- `UPPERCASE_NAMES`: Nombres en mayúsculas

### 4. Información de Estado de Miembros
**Requerimiento**: Mostrar salud, mana/energy/rage, buffs, debuffs y estado (offline/muerto).

**Implementación**:
- `core.lua:222-233`: Actualización de salud (`UpdateMemberHealth`)
- `core.lua:259-264`: Actualización de power (`UpdateMemberPower`)
- `core.lua:180-220`: Gestión de auras (`UpdateMemberAuras`)
- `Templates.xml:26-48`: StatusBars para salud y power
- `Templates.xml:49-70`: Botones de aura (4 buffs máximo)
- `Templates.xml:74-81`: Indicador de debuff

### 5. Predicción de Heals
**Requerimiento**: Mostrar heals entrantes antes de que se completen.

**Implementación**:
- `libs/libpredict.lua`: Librería completa para predicción
- `core.lua:235-257`: Visualización de heals entrantes (`UpdateMemberIncomingHeal`)
- `Templates.xml:33-36`: Barra de heal entrante

**Funcionalidades de libpredict**:
- Cache de cantidades de heal por hechizo
- Detección de inicio/parada de casteo
- Soporte para Prayer of Healing (heal en área)
- Manejo de delays y interrupciones

### 6. Detección de Rango
**Requerimiento**: Indicar visualmente si los miembros están en rango de hechizos.

**Implementación**:
- `libs/librange.lua`: Sistema de detección de rango
- `scripts.lua:116-122`: Aplicación de alpha según rango
- Usa hechizos de 40 yardas específicos por clase
- Evita conflictos con combat y otras actividades

### 7. Interacción con Marcos
**Requerimiento**: Click izquierdo para target, click derecho para menú contextual, tooltips informativos.

**Implementación**:
- `scripts.lua:91-107`: Handlers de click
- `scripts.lua:59-63`: Tooltips al hacer hover
- `scripts.lua:132-148`: Aura tooltips y clicks
- Soporte para targeting y menús de party

### 8. Arrastrar y Redimensionar
**Requerimiento**: Poder mover y redimensionar el marco en modo configuración.

**Implementación**:
- `scripts.lua:4-19`: Drag & drop con Shift+drag para resize
- `scripts.lua:34-56`: Cálculo dinámico de tamaños
- `options.lua:64-86`: Toggle de modo edición con `/crap`

### 9. Integración con Clique
**Requerimiento**: Soporte para click-casting usando el addon Clique.

**Implementación**:
- `plugins/clique.lua`: Plugin completo para Clique
- Registra clicks adicionales (middle, button4, button5)
- Hook del evento OnClick para integración

### 10. Sistema de Librerías
**Requerimiento**: Funcionalidades avanzadas mediante librerías reutilizables.

**Implementación**:
- `libs/libspell.lua`: Información detallada de hechizos
- `libs/libtipscan.lua`: Scanner universal de tooltips
- Todas las librerías son de pfUI (framework de Shagu)

## Eventos del Sistema

### Eventos Principales (core.lua)
- `PLAYER_ENTERING_WORLD`: Inicialización
- `PARTY_MEMBERS_CHANGED`: Cambios en party
- `RAID_ROSTER_UPDATE`: Cambios en raid

### Eventos de Miembros (scripts.lua)
- `UNIT_AURA`: Actualización de buffs/debuffs
- `UNIT_DISPLAYPOWER`: Cambio de tipo de power
- `UNIT_HEALTH`: Cambio de salud
- `UNIT_ENERGY/MANA/RAGE`: Cambio de resources

### Eventos de Predicción (libpredict.lua)
- `CHAT_MSG_SPELL_SELF_BUFF`: Detección de heals completados
- `SPELLCAST_START/STOP/FAILED/INTERRUPTED/DELAYED`: Control de casteo

## Arquitectura Técnica

### Patrón de Diseño
- **Modular**: Separación clara entre core, UI, opciones y librerías
- **Event-driven**: Uso extensivo del sistema de eventos de WoW
- **Template-based**: XML templates para consistencia de UI
- **Plugin-ready**: Arquitectura extensible para plugins

### Gestión de Estado
- Configuración persistente en `CRAP_Config` (por personaje)
- Cache de datos en `CRAP_Cache` (por personaje)
- Estado temporal en variables locales y frames

### Optimizaciones
- Cache de información de hechizos y rangos
- Throttling de actualizaciones (OnUpdate con intervalos)
- Lazy loading de datos costosos
- Reutilización de scanners de tooltips

## Puntos de Extensión Identificados

### 1. Nuevos Indicadores de Estado
- **Ubicación**: `core.lua:UpdateMember`
- **Posibilidad**: Agregar indicadores de threat, PvP, etc.

### 2. Más Opciones de Configuración
- **Ubicación**: `options.lua:options`
- **Posibilidad**: Transparencia, animaciones, filtros de buffs

### 3. Layouts Adicionales
- **Ubicación**: `core.lua:35-39` y `GroupFrame.xml`
- **Posibilidad**: Layouts circulares, por rol, etc.

### 4. Integración con Otros Addons
- **Ubicación**: `plugins/`
- **Posibilidad**: Plugins para otros addons de click-casting o UI

### 5. Información Adicional de Miembros
- **Ubicación**: `Templates.xml:GroupMemberFrameTemplate`
- **Posibilidad**: Mostrar clase, nivel, zona, etc.

## Consideraciones para Desarrollo Futuro

### Compatibilidad
- El código está específicamente diseñado para WoW 1.12
- Usa APIs y eventos específicos de Vanilla
- Las librerías son de pfUI, mantenidas por la comunidad

### Performance
- El addon maneja hasta 40 miembros simultáneamente
- Usa throttling y caching para optimizar rendimiento
- Evita actualizaciones innecesarias mediante flags

### Extensibilidad
- Arquitectura modular permite agregar funcionalidades
- Sistema de plugins bien definido
- Templates XML facilitan modificaciones de UI

### Validación y Testing

#### ✅ **Validación de Sintaxis con Lua**
Para futuras features, usar este comando para validar sintaxis:
```powershell
# Validar sintaxis sin ejecutar (evita errores de funciones de WoW)
lua -e "local f, err = loadfile('archivo.lua'); if f then print('✅ Sintaxis OK') else print('❌ Error:', err) end"
```

#### ⚠️ **IMPORTANTE: Funciones de WoW**
- **NO validar funciones específicas de WoW** como `CreateFrame`, `UnitIsPartyLeader`, `GetRaidRosterInfo`, etc.
- Estas funciones NO existen en Lua estándar y causarán errores de runtime
- Los errores tipo `attempt to call global 'CreateFrame' (a nil value)` son **NORMALES** y **ESPERADOS**
- Solo validar **sintaxis Lua**, no funcionalidad de WoW

#### 🎯 **Método de Validación Recomendado**
1. **Sintaxis**: Usar `loadfile()` para verificar sintaxis Lua
2. **Funcionalidad**: Solo testear en WoW client (in-game)
3. **Estructura**: Verificar que las funciones y llamadas estén en los lugares correctos

#### 📝 **Checklist para Nuevas Features**
- [ ] Sintaxis Lua validada con `loadfile()`
- [ ] Funciones agregadas en los archivos correctos
- [ ] Eventos registrados si es necesario
- [ ] Templates XML actualizados si requiere UI
- [ ] Llamadas a nuevas funciones agregadas en lugares apropiados
- [ ] Documentación actualizada

Este análisis proporciona una base sólida para entender y extender el addon CRAP, identificando tanto la funcionalidad actual como las oportunidades de mejora.

