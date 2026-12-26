local util = {}
function util.sum(t) local n = 0 for _, v in pairs(t) do n = n + v end return n end
return util
