-- Audio-only files: show cover art if any (embedded or cover.jpg etc.),
-- otherwise fall back to a glowing stereo-scope visualizer.
mp.register_event("file-loaded", function()
    local aid
    for _, t in ipairs(mp.get_property_native("track-list")) do
        if t.type == "video" then return end
        if t.type == "audio" and t.selected then aid = t.id end
    end
    if not aid then return end
    -- stereo scope with glowing trails (lagfun) and slowly cycling colors
    local vf = "avectorscope=s=480x270:r=30:zoom=1.5:draw=line:scale=sqrt"
        .. ":rc=255:gc=120:bc=40:rf=12:gf=12:bf=12"
        .. ",format=gbrp,lagfun=decay=0.96,gblur=sigma=1.5,hue=H=t*0.6:s=1.4"
    -- file-local: reset automatically when the next file starts
    mp.set_property("file-local-options/lavfi-complex",
        "[aid" .. aid .. "] asplit [ao][a]; [a] " .. vf .. " [vo]")
end)
