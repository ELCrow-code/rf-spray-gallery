-- FiveM Project 2026-12-05: staff-picked image gallery for Peak Sprays

Peak = Peak or {}
Peak.Server = Peak.Server or {}

local GalleryCache = {}

local function UniquePush(list, seen, file)
    local clean = PeakGalleryFileName(file)
    if not clean or seen[clean] then return end
    local folder = Config.GalleryFolder or 'gallery'
    if not LoadResourceFile(GetCurrentResourceName(), folder .. '/' .. clean) then
        return
    end
    seen[clean] = true
    local id = clean:gsub('%.png$', '')
    local label = (Config.GalleryLabels and Config.GalleryLabels[id]) or id:gsub('_', ' ')
    list[#list + 1] = {
        id = id,
        file = clean,
        label = label,
        url = PeakGalleryCfxUrl(clean),
        nuiUrl = PeakGalleryNuiUrl(clean),
    }
end

local function AutoListFromDisk()
    local found = {}
    if Config.GalleryAutoList == false then return found end
    local resPath = GetResourcePath(GetCurrentResourceName())
    if not resPath or resPath == '' then return found end
    local folder = Config.GalleryFolder or 'gallery'
    local galleryPath = (resPath .. '/' .. folder):gsub('\\', '/')
    local winPath = galleryPath:gsub('/', '\\')
    local cmd = ('dir /b "%s\\*.png"'):format(winPath)
    local handle = io.popen(cmd)
    if not handle then return found end
    for line in handle:lines() do
        local clean = PeakGalleryFileName(line:gsub('%s+$', ''))
        if clean then found[#found + 1] = clean end
    end
    handle:close()
    table.sort(found)
    return found
end

function Peak.Server.RefreshGallery()
    local list, seen = {}, {}
    -- Labels first so known art stays at the front in a stable order
    if type(Config.GalleryLabels) == 'table' then
        local keys = {}
        for id in pairs(Config.GalleryLabels) do keys[#keys + 1] = id end
        table.sort(keys)
        for _, id in ipairs(keys) do
            UniquePush(list, seen, id .. '.png')
        end
    end
    for _, file in ipairs(AutoListFromDisk()) do
        UniquePush(list, seen, file)
    end
    GalleryCache = list
    return list
end

function Peak.Server.GetGallery()
    if not GalleryCache or #GalleryCache == 0 then
        Peak.Server.RefreshGallery()
    end
    return GalleryCache
end

function Peak.Server.IsGalleryFile(file)
    local clean = PeakGalleryFileName(file)
    if not clean then return false end
    for _, entry in ipairs(Peak.Server.GetGallery()) do
        if entry.file == clean or entry.id == clean:gsub('%.png$', '') then
            return true, entry
        end
    end
    return false
end

--- Returns true when an image layer/stroke is a staff gallery image only.
function Peak.Server.ValidateGalleryImage(layer)
    if Config.ImageSpraysEnabled ~= true then
        return false, 'Image sprays are disabled'
    end
    if type(layer) ~= 'table' then
        return false, 'Invalid image'
    end
    local sourceType = layer.sourceType or (layer.data and 'raster' or (layer.file and 'gallery' or 'url'))
    if sourceType ~= 'gallery' then
        return false, 'Only staff gallery images can be used'
    end
    local file = layer.file or layer.galleryFile or layer.url
    local ok, entry = Peak.Server.IsGalleryFile(file)
    if not ok then
        return false, 'That gallery image is not on this server'
    end
    -- Rewrite to a known local path so a client cannot sneak a remote URL
    layer.sourceType = 'gallery'
    layer.file = entry.file
    layer.url = entry.nuiUrl
    layer.data = nil
    layer.dataUrl = nil
    return true
end

CreateThread(function()
    Wait(0)
    local list = Peak.Server.RefreshGallery()
    print(('[peak-sprays] FiveM Project: loaded %d staff gallery image(s)'):format(#list))
end)

if Peak.Server.RegisterCallback then
    Peak.Server.RegisterCallback('peak-sprays:getGallery', function()
        return Peak.Server.GetGallery()
    end)
else
    -- RegisterUsableItem/RegisterCallback may not exist until bridge.lua loads.
    -- Re-register after a tick if needed.
    CreateThread(function()
        while not Peak.Server.RegisterCallback do Wait(100) end
        Peak.Server.RegisterCallback('peak-sprays:getGallery', function()
            return Peak.Server.GetGallery()
        end)
    end)
end
