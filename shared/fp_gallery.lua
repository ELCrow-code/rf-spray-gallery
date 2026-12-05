-- FiveM Project 2026-12-05: staff-picked image gallery and tagging limits for Peak Sprays

Config.EnableVersionChecker = false

-- Text scenes / signs stay off (players use the graffiti studio for text tags)
Config.ScenesEnabled = false
Config.SceneUseCommand = false
Config.SceneUseItem = false

-- Images are gallery-only: no remote URLs, no clipboard/drag-drop raster
Config.ImageSpraysEnabled = true
Config.ImageAllowedHosts = {}
Config.PlayerImageImportEnabled = false
Config.ImportExportEnabled = false

Config.GalleryEnabled = true
Config.GalleryAutoList = true
Config.GalleryFolder = 'gallery'

-- Optional nicer labels for gallery file names (without .png). Auto-listed
-- files still appear if they are not in this table.
Config.GalleryLabels = {
    ['rf_logo'] = 'Rank & File',
    ['crown'] = 'Crown',
    ['star'] = 'Star',
}

-- FiveM Project: max active spray paintings per player (identifier)
Config.MaxPaintingsPerPlayer = 10

-- /sprayadmin uses Config.AdminAce = 'admin', which group.admin already has
-- via permissions.cfg (`add_ace group.admin admin allow`).

local function SanitizeGalleryFile(name)
    if type(name) ~= 'string' then return nil end
    name = name:match('([^/\\]+)$') or name
    name = name:lower()
    if not name:match('^[%w%._%-]+%.png$') then return nil end
    if name:find('%.%.') then return nil end
    return name
end

function PeakGalleryFileName(name)
    return SanitizeGalleryFile(name)
end

function PeakGalleryNuiUrl(file)
    local clean = SanitizeGalleryFile(file)
    if not clean then return nil end
    return ('nui://peak-sprays/gallery/%s'):format(clean)
end

function PeakGalleryCfxUrl(file)
    local clean = SanitizeGalleryFile(file)
    if not clean then return nil end
    return ('https://cfx-nui-peak-sprays/gallery/%s'):format(clean)
end
