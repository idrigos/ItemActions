local ADDON, ns = ...

ns.debugOn = false

function ns.Print(...)
	print("|cffffd200" .. ADDON .. "|r", ...)
end

function ns.Debug(...)
	if ns.debugOn then print("|cff88ccff" .. ADDON .. "|r", ...) end
end

function ns.Warn(text)
	UIErrorsFrame:AddMessage(ADDON .. ": " .. text, 1, 0.3, 0.3)
end

function ns.FrameName(frame)
	return frame and (frame.GetName and frame:GetName() or tostring(frame)) or "nil"
end
