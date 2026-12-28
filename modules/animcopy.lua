-- Clean bridge to Standalone Zero-Delay Animation Copy (_G.AnimCopySys)
local AnimCopy = {}

function AnimCopy.getSys()
	return _G.AnimCopySys
end

function AnimCopy.start(targetPlr, mode, dist)
	local sys = _G.AnimCopySys
	if not sys then return false, "AnimCopy engine not loaded" end
	if mode then sys.sideMode = mode end
	if dist then sys.sideDistance = dist end
	return sys:Start(targetPlr)
end

function AnimCopy.stop()
	local sys = _G.AnimCopySys
	if sys and type(sys.Stop) == "function" then
		pcall(function() sys:Stop(false) end)
		return true
	end
	return false
end

function AnimCopy.snap(targetPlr)
	local sys = _G.AnimCopySys
	if sys and type(sys.SnapSideBySideOnce) == "function" then
		return sys:SnapSideBySideOnce(targetPlr)
	end
	return false
end

return AnimCopy
