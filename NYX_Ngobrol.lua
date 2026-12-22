--!nocheck
-- NYX HUB | Ngobrol (PlaceId 120454553075568) | Luau, executor client-side
-- RightShift / tombol "MENU: ON/OFF" = buka-tutup | G / tombol "◎" = emote wheel
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local env = (getgenv and getgenv()) or _G
if env.NYX_UNLOAD then pcall(env.NYX_UNLOAD) end

local BLUE, RED = Color3.fromRGB(56, 132, 255), Color3.fromRGB(255, 62, 85)
local BG, CARD, TEXT, DIM = Color3.fromRGB(13, 14, 22), Color3.fromRGB(23, 25, 38), Color3.fromRGB(238, 240, 250), Color3.fromRGB(140, 146, 170)

local conns, cleanups = {}, {}
local alive = true
local function bind(signal, fn) local c = signal:Connect(fn); table.insert(conns, c); return c end
local function char() return LP.Character end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function root() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function safeRequire(...)
	local node = RS
	for _, name in ipairs({ ... }) do
		node = node:WaitForChild(name, 4)
		if not node then return nil end
	end
	local done, result = false, nil
	task.spawn(function()
		local ok, value = pcall(require, node)
		result, done = ok and value or nil, true
	end)
	local started = os.clock()
	while not done and os.clock() - started < 3 do task.wait() end
	return result
end

---------------------------------------------------------------- UI kit
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
local function accent(o) new("UIGradient", { Color = ColorSequence.new(BLUE, RED), Rotation = 25 }, o) end
local function outline(o)
	local s = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
	accent(s)
end

local gui = new("ScreenGui", { Name = "NYXHub", ResetOnSpawn = false, DisplayOrder = 999 }, nil)
local okParent = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okParent or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local function button(parent, text, size, fn)
	local b = new("TextButton", { Size = size, BackgroundColor3 = CARD, Text = text, TextColor3 = TEXT,
		Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = true, BorderSizePixel = 0 }, parent)
	round(b)
	if fn then bind(b.Activated, function()
		local ok, err = pcall(fn, b)
		if not ok then warn("[NYX]", err) end
	end) end
	return b
end

local win = new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
	Size = UDim2.fromOffset(500, 320), BackgroundColor3 = BG, BorderSizePixel = 0, Active = true }, gui)
round(win, 14); outline(win)
local scale = new("UIScale", {}, win)
local function fit()
	local v = workspace.CurrentCamera.ViewportSize
	scale.Scale = math.clamp(math.min(v.X / 540, v.Y / 370), .55, 1.15)
end
fit(); bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit)

local head = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Active = true }, win)
local title = new("TextLabel", { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1,
	Text = "NYX  •  NGOBROL", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = Color3.new(1, 1, 1) }, head)
accent(title)
local status = new("TextLabel", { Position = UDim2.new(0, 130, 1, -24), Size = UDim2.new(1, -142, 0, 18), BackgroundTransparency = 1,
	Text = "siap.", TextColor3 = DIM, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd }, win)
local function say(t) status.Text = t end
button(head, "—", UDim2.fromOffset(28, 26), function() win.Visible = false end).Position = UDim2.new(1, -38, 0, 7)

local dragging, dragStart, startPos
bind(head.InputBegan, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging, dragStart, startPos = i, i.Position, win.Position
	end
end)
bind(UIS.InputChanged, function(i)
	if dragging and (i == dragging or i.UserInputType == Enum.UserInputType.MouseMovement) then
		local d = i.Position - dragStart
		win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)
bind(UIS.InputEnded, function(i)
	if i == dragging or i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = nil end
end)

local menuBtn = button(gui, "", UDim2.fromOffset(92, 36))
menuBtn.Position = UDim2.new(0, 10, .4, 0); menuBtn.Font = Enum.Font.GothamBold; outline(menuBtn)
local function syncMenu()
	menuBtn.Text = win.Visible and "MENU: ON" or "MENU: OFF"
	menuBtn.BackgroundColor3 = win.Visible and BLUE or RED
end
bind(win:GetPropertyChangedSignal("Visible"), syncMenu); syncMenu()
local press, pressPos, btnStart, moved
bind(menuBtn.InputBegan, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		press, pressPos, btnStart, moved = i, i.Position, menuBtn.Position, false
	end
end)
bind(UIS.InputChanged, function(i)
	if press and (i == press or i.UserInputType == Enum.UserInputType.MouseMovement) then
		local d = i.Position - pressPos
		if d.Magnitude > 8 then moved = true end
		if moved then menuBtn.Position = UDim2.new(btnStart.X.Scale, btnStart.X.Offset + d.X, btnStart.Y.Scale, btnStart.Y.Offset + d.Y) end
	end
end)
bind(UIS.InputEnded, function(i)
	if press and (i == press or i.UserInputType == Enum.UserInputType.MouseButton1) then
		press = nil
		if not moved then win.Visible = not win.Visible end
	end
end)

local side = new("Frame", { Position = UDim2.fromOffset(10, 46), Size = UDim2.new(0, 110, 1, -56), BackgroundTransparency = 1 }, win)
new("UIListLayout", { Padding = UDim.new(0, 6) }, side)
local pages, tabs = {}, {}
local function page(name)
	local p = new("ScrollingFrame", { Position = UDim2.fromOffset(130, 46), Size = UDim2.new(1, -140, 1, -74), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false }, win)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	pages[name] = p
	tabs[name] = button(side, name, UDim2.new(1, 0, 0, 34), function()
		for n, pg in pairs(pages) do
			pg.Visible = n == name
			tabs[n].BackgroundColor3 = n == name and BLUE:Lerp(RED, .5) or CARD
		end
	end)
	return p
end
local order = 0
local function place(o) order += 1; o.LayoutOrder = order; return o end
local function label(p, t)
	local l = place(new("TextLabel", { Size = UDim2.new(1, -8, 0, 20), BackgroundTransparency = 1, Text = t:upper(), Font = Enum.Font.GothamBold,
		TextSize = 11, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left }, p))
	accent(l); return l
end
local function action(p, t, fn) return place(button(p, t, UDim2.new(1, -8, 0, 32), fn)) end
local function toggle(p, t, fn)
	local on = false
	local b
	local function set(v)
		on = v
		b.Text = (on and "●  " or "○  ") .. t
		b.BackgroundColor3 = on and BLUE:Lerp(RED, .35) or CARD
		fn(on)
	end
	b = action(p, "○  " .. t, function() set(not on) end)
	table.insert(cleanups, function() if on then set(false) end end)
	return set
end
local function stepper(p, name, min, max, step, value, fn)
	local row = place(new("Frame", { Size = UDim2.new(1, -8, 0, 32), BackgroundColor3 = CARD, BorderSizePixel = 0 }, p)); round(row)
	local txt = new("TextLabel", { Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -80, 1, 0), BackgroundTransparency = 1,
		TextColor3 = TEXT, Font = Enum.Font.GothamMedium, TextSize = 13 }, row)
	local function set(v) value = math.clamp(v, min, max); txt.Text = name .. ": " .. value; fn(value) end
	local minus = button(row, "−", UDim2.fromOffset(34, 26), function() set(value - step) end); minus.Position = UDim2.fromOffset(3, 3); minus.BackgroundColor3 = BLUE
	local plus = button(row, "+", UDim2.fromOffset(34, 26), function() set(value + step) end); plus.Position = UDim2.new(1, -37, 0, 3); plus.BackgroundColor3 = RED
	txt.Text = name .. ": " .. value
end
local function input(p, hint, fn)
	local box = place(new("TextBox", { Size = UDim2.new(1, -8, 0, 32), BackgroundColor3 = CARD, BorderSizePixel = 0, Text = "",
		PlaceholderText = hint, PlaceholderColor3 = DIM, TextColor3 = TEXT, Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false }, p))
	round(box)
	if fn then bind(box.FocusLost, function(enter) if enter then fn(box.Text) end end) end
	return box
end
local function container(p)
	local f = place(new("Frame", { Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, p))
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	return f
end
local function clear(f) for _, c in ipairs(f:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end end
local function listButton(f, t, fn)
	local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = CARD, BorderSizePixel = 0, Text = t, TextColor3 = TEXT,
		Font = Enum.Font.Gotham, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd }, f)
	round(b, 6); b.Activated:Connect(fn) -- ikut hancur bersama tombolnya
	return b
end

---------------------------------------------------------------- Gerak
local pMove = page("Gerak")
local upHeld, downHeld = false, false
local pad = new("Frame", { AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -90, .5, 0), Size = UDim2.fromOffset(52, 112),
	BackgroundTransparency = 1, Visible = false }, gui)
local function hold(t, y, setter)
	local b = button(pad, t, UDim2.fromOffset(52, 52)); b.Position = UDim2.fromOffset(0, y); outline(b)
	bind(b.InputBegan, function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then setter(true) end end)
	bind(b.InputEnded, function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then setter(false) end end)
end
hold("▲", 0, function(v) upHeld = v end); hold("▼", 60, function(v) downHeld = v end)
local function vertical()
	if UIS:GetFocusedTextBox() then return 0 end
	local u = upHeld or UIS:IsKeyDown(Enum.KeyCode.Space)
	local d = downHeld or UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q)
	return (u and 1 or 0) - (d and 1 or 0)
end
local function moveDir3D() -- WASD / joystick, mengikuti arah kamera
	local h, cam = hum(), workspace.CurrentCamera
	if not h then return Vector3.zero end
	local flat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	if flat.Magnitude < 1e-3 then return h.MoveDirection end
	local look = CFrame.lookAt(Vector3.zero, flat.Unit)
	local rel = look:VectorToObjectSpace(h.MoveDirection)
	return cam.CFrame.LookVector * -rel.Z + cam.CFrame.RightVector * rel.X
end

local flySpeed, flying, freecam = 60, false, false
label(pMove, "Fly & Freecam")
local setFly, setFree
setFly = toggle(pMove, "Fly", function(on)
	if on and freecam then setFree(false) end
	flying = on; pad.Visible = flying or freecam
	local h = hum(); if h then h.PlatformStand = on end
	local r = root(); if r and not on then r.AssemblyLinearVelocity = Vector3.zero end
end)
local camPos, yaw, pitch, anchored
setFree = toggle(pMove, "Freecam (geser layar / klik kanan = lihat)", function(on)
	if on and flying then setFly(false) end
	freecam = on; pad.Visible = flying or freecam
	local cam, r = workspace.CurrentCamera, root()
	if on then
		camPos = cam.CFrame.Position
		pitch, yaw = cam.CFrame:ToOrientation()
		cam.CameraType = Enum.CameraType.Scriptable
		anchored = r
		if r then r.Anchored = true end
	else
		cam.CameraType = Enum.CameraType.Custom
		local h = hum(); if h then cam.CameraSubject = h end
		if anchored then anchored.Anchored = false; anchored = nil end
		UIS.MouseBehavior = Enum.MouseBehavior.Default
	end
end)
stepper(pMove, "Kecepatan terbang", 20, 300, 20, flySpeed, function(v) flySpeed = v end)
bind(UIS.InputChanged, function(i, processed)
	if not freecam then return end
	local look = (i.UserInputType == Enum.UserInputType.Touch and not processed)
		or (i.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
	if look then
		yaw -= i.Delta.X * .006
		pitch = math.clamp(pitch - i.Delta.Y * .006, -1.5, 1.5)
	end
end)

label(pMove, "Karakter")
local speed, speedOn, oldSpeed = 32, false, nil
toggle(pMove, "Kunci WalkSpeed", function(on)
	speedOn = on
	local h = hum()
	if on then oldSpeed = h and h.WalkSpeed elseif h then h.WalkSpeed = oldSpeed or 16 end
end)
stepper(pMove, "WalkSpeed", 8, 200, 8, speed, function(v) speed = v end)
local gravity, gravOn, oldGrav = 100, false, workspace.Gravity
toggle(pMove, "Custom Gravity", function(on)
	gravOn = on
	if on then oldGrav = workspace.Gravity; workspace.Gravity = gravity else workspace.Gravity = oldGrav end
end)
stepper(pMove, "Gravity", 0, 400, 20, gravity, function(v) gravity = v; if gravOn then workspace.Gravity = v end end)

bind(Run.RenderStepped, function(dt)
	local cam, h, r = workspace.CurrentCamera, hum(), root()
	if speedOn and h then h.WalkSpeed = speed end
	if flying and r and h then
		h.PlatformStand = true
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		local step = (moveDir3D() + Vector3.yAxis * vertical()) * flySpeed * dt
		local flat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		local pos = r.Position + step
		r.CFrame = flat.Magnitude > 1e-3 and CFrame.lookAt(pos, pos + flat) or (r.CFrame + step)
	elseif freecam then
		local rot = CFrame.fromOrientation(pitch, yaw, 0)
		cam.CFrame = rot + camPos
		camPos += (moveDir3D() + Vector3.yAxis * vertical()) * flySpeed * dt
		cam.CFrame = rot + camPos
	end
end)

---------------------------------------------------------------- Pemain
local pPlayer = page("Pemain")
local selected
label(pPlayer, "Pilih pemain")
local search = input(pPlayer, "cari nama...")
local plist = container(pPlayer)
local chosen = label(pPlayer, "Target: -")
local function refresh()
	clear(plist)
	local q, n = search.Text:lower(), 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and (plr.Name:lower():find(q, 1, true) or plr.DisplayName:lower():find(q, 1, true)) then
			n += 1
			listButton(plist, plr.DisplayName .. "  @" .. plr.Name, function() selected = plr; chosen.Text = "TARGET: " .. plr.Name end)
			if n >= 6 then break end
		end
	end
end
bind(search:GetPropertyChangedSignal("Text"), refresh)
bind(Players.PlayerAdded, refresh)
bind(Players.PlayerRemoving, function(p)
	if selected == p then selected = nil; chosen.Text = "TARGET: -" end
	task.defer(refresh)
end)
local function targetPart()
	return selected and selected.Character and selected.Character:FindFirstChild("HumanoidRootPart")
end
local function teleport(cf)
	local c = char()
	if not c or not root() then return say("karakter belum siap") end
	local h = hum()
	if h and h.SeatPart then h.Sit = false; task.wait(.15) end
	c:PivotTo(cf)
end
action(pPlayer, "Teleport ke target", function()
	local t = targetPart()
	if t then teleport(t.CFrame * CFrame.new(0, 0, 4)) else say("pilih target dulu") end
end)
local viewing = false
local setView = toggle(pPlayer, "View target", function(on)
	viewing = on
	if not on then local h = hum(); if h then workspace.CurrentCamera.CameraSubject = h end end
end)
bind(Run.Heartbeat, function()
	if not viewing then return end
	local h = selected and selected.Character and selected.Character:FindFirstChildOfClass("Humanoid")
	if h then workspace.CurrentCamera.CameraSubject = h else setView(false) end
end)

local espOn, marks = false, {}
local function clearEsp() for p, h in pairs(marks) do h:Destroy(); marks[p] = nil end end
toggle(pPlayer, "ESP semua pemain (bagus buat Hide & Seek)", function(on) espOn = on; if not on then clearEsp() end end)
task.spawn(function()
	while alive do
		if espOn then
			for p, h in pairs(marks) do
				if not p.Parent or h.Adornee ~= p.Character then h:Destroy(); marks[p] = nil end
			end
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LP and p.Character and not marks[p] then
					marks[p] = new("Highlight", { Adornee = p.Character, FillColor = BLUE, OutlineColor = RED, FillTransparency = .6,
						DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, gui)
				end
			end
		end
		task.wait(1)
	end
end)

---------------------------------------------------------------- Minigame
local pGame = page("Minigame")
local Net = safeRequire("Shared", "Net")

label(pGame, "Billiards")
-- garis panjang digambar sendiri dari garis pendek bawaan game
local HALF_X, HALF_Z = 9.7, 4.7 -- meja 20x10 dikurangi radius bola
local longGuide, segments = false, {}
local guideFolder = new("Folder", { Name = "NYXGuide" }, workspace)
table.insert(cleanups, function() guideFolder:Destroy() end)

local function findGuide()
	for _, c in ipairs(workspace:GetChildren()) do
		if c.Name == "Guide" and c:FindFirstChild("TargetLine") and c:FindFirstChild("CueLine") then return c end
	end
end
local origins, lastScan = {}, -10
local function nearestOrigin(pos)
	if os.clock() - lastScan > 5 then
		lastScan = os.clock(); table.clear(origins)
		for _, d in ipairs(workspace:GetDescendants()) do
			if d.Name == "Origin" and d:IsA("BasePart") and d.Parent:GetAttribute("TableId") then table.insert(origins, d) end
		end
	end
	local best, dist = nil, 16
	for _, o in ipairs(origins) do
		local m = (o.Position - pos).Magnitude
		if o.Parent and m < dist then best, dist = o, m end
	end
	return best
end
local used = 0
local function segment(a, b, color)
	local length = (b - a).Magnitude
	if length < .03 then return end
	used += 1
	local part = segments[used]
	if not part then
		part = new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
			Material = Enum.Material.Neon }, guideFolder)
		segments[used] = part
	end
	part.Color, part.Transparency = color, .15
	part.Size = Vector3.new(.06, .02, length)
	part.CFrame = CFrame.lookAt((a + b) / 2, b)
end
local function extend(line, origin, color)
	if not line or line.Transparency > .99 then return end
	local cf = origin.CFrame
	local start = cf:PointToObjectSpace(line.Position - line.CFrame.LookVector * (line.Size.Z / 2))
	local dir = cf:VectorToObjectSpace(line.CFrame.LookVector)
	local x, z, y = start.X, start.Z, start.Y
	local flat = Vector2.new(dir.X, dir.Z)
	if flat.Magnitude < 1e-3 then return end
	local dx, dz = flat.Unit.X, flat.Unit.Y
	for _ = 1, 4 do -- garis awal + 3 pantulan
		local tx = math.abs(dx) > 1e-4 and ((dx > 0 and HALF_X or -HALF_X) - x) / dx or math.huge
		local tz = math.abs(dz) > 1e-4 and ((dz > 0 and HALF_Z or -HALF_Z) - z) / dz or math.huge
		local t = math.max(math.min(tx, tz), 0)
		local nx, nz = x + dx * t, z + dz * t
		segment(cf:PointToWorldSpace(Vector3.new(x, y, z)), cf:PointToWorldSpace(Vector3.new(nx, y, nz)), color)
		x, z = nx, nz
		local corner = math.abs(x) > HALF_X - .6 and math.abs(z) > HALF_Z - .6
		local middle = math.abs(x) < .6 and math.abs(z) > HALF_Z - .1
		if corner or middle then break end -- masuk kantong
		if tx < tz then dx = -dx else dz = -dz end
	end
end
local function drawGuide()
	used = 0
	if longGuide then
		local guide = findGuide()
		local ghost = guide and guide:FindFirstChild("GhostBall")
		if ghost and ghost.Transparency < .99 then
			local origin = nearestOrigin(ghost.Position)
			if origin then
				extend(guide.TargetLine, origin, RED)
				extend(guide.CueLine, origin, BLUE)
			end
		end
	end
	for i = used + 1, #segments do segments[i].Transparency = 1 end
end
Run:BindToRenderStep("NYXGuide", Enum.RenderPriority.Last.Value, drawGuide)
table.insert(cleanups, function() Run:UnbindFromRenderStep("NYXGuide") end)
toggle(pGame, "Garis bidik panjang (pantulan)", function(on)
	longGuide = on
	say(on and "duduk di meja billiards lalu bidik" or "garis panjang mati")
end)

label(pGame, "Badminton")
local autoBad, lastHit = false, 0
toggle(pGame, "Auto pukul", function(on) autoBad = on and Net ~= nil end)
bind(Run.Heartbeat, function()
	if not autoBad or os.clock() - lastHit < .45 then return end
	local r = root(); if not r then return end
	for _, m in ipairs(workspace:GetDescendants()) do
		if m.Name == "Shuttle" and m:FindFirstChild("Cork") then
			if (m:GetPivot().Position - r.Position).Magnitude < 9 then
				lastHit = os.clock(); pcall(Net.Fire, "ZelineBadminton/Hit", 1)
			end
			return
		end
	end
	lastHit = os.clock() -- belum ada kok: jangan scan tiap frame
end)

label(pGame, "Catur")
local Rules = safeRequire("ZelineCatur", "ZelineCaturRules")
local chessState
local hintLabel = label(pGame, "Saran: -")
if Net then task.spawn(function()
	pcall(function()
		local c = Net.On("ZelineCatur/State", function(s) chessState = s end)
		if alive then table.insert(conns, c) else c:Disconnect() end
	end)
end) end
local VALUE = { P = 1, N = 3, B = 3.2, R = 5, Q = 9, K = 0 }
local function square(i) return string.char(97 + (i - 1) % 8) .. ((i - 1) // 8 + 1) end
local function bestMove(s)
	local best, bestScore
	for _, m in ipairs(Rules.legalMoves(s)) do
		local b = table.clone(s.board)
		local piece, taken = b[m.from], b[m.to]
		b[m.to] = m.promo and (s.turn .. m.promo) or piece
		b[m.from] = ""
		local n = { board = b, turn = s.turn == "w" and "b" or "w", castle = {}, half = 0, full = 1, hist = {} }
		local score = (taken ~= "" and VALUE[taken:sub(2)] or 0) + (m.promo and 8 or 0)
		local replies = Rules.legalMoves(n)
		if #replies == 0 then
			score = Rules.status(n) == "checkmate" and 1000 or score - 5
		else
			local worst = 0
			for _, rep in ipairs(replies) do
				local v = b[rep.to]
				if v ~= "" then worst = math.max(worst, VALUE[v:sub(2)] or 0) end
			end
			score -= worst
		end
		local file, rank = (m.to - 1) % 8, (m.to - 1) // 8
		score += (7 - math.abs(file - 3.5) - math.abs(rank - 3.5)) * .03
		if not bestScore or score > bestScore then best, bestScore = m, score end
	end
	return best
end
action(pGame, "Saran langkah", function()
	if not (Net and Rules) then hintLabel.Text = "SARAN: modul catur gak kebuka"; return end
	local ok, fresh = pcall(Net.Invoke, "ZelineCatur/GetState")
	if ok and type(fresh) == "table" then chessState = fresh end
	local s = chessState
	if not (s and s.board and s.turn) then hintLabel.Text = "SARAN: duduk dan mulai main dulu"; return end
	local seat = hum() and hum().SeatPart
	local mine = seat and (seat.Name == "KursiPutih" and "w" or seat.Name == "KursiHitam" and "b")
	if mine and mine ~= s.turn then hintLabel.Text = "SARAN: tunggu giliranmu"; return end
	local copy = table.clone(s); copy.castle = s.castle or {}; copy.hist = s.hist or {}; copy.half = s.half or 0
	local good, m = pcall(bestMove, copy)
	hintLabel.Text = (good and m) and ("SARAN: " .. square(m.from) .. " → " .. square(m.to)) or "SARAN: gak ketemu langkah"
end)

label(pGame, "Ular Tangga")
local autoRoll = false
toggle(pGame, "Auto roll (pas giliranmu)", function(on) autoRoll = on and Net ~= nil end)
task.spawn(function()
	while alive do
		if autoRoll then pcall(Net.Fire, "ZelineUlarTangga/Action", "Roll") end
		task.wait(1.5)
	end
end)

label(pGame, "Teleport ke meja (UNO, Catur, dll)")
local tables = container(pGame)
action(pGame, "Scan meja minigame", function()
	clear(tables)
	local found = {}
	local folder = workspace:FindFirstChild("ZelineMinigame")
	if folder then for _, c in ipairs(folder:GetChildren()) do table.insert(found, c) end end
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("Model") and d.Name:sub(1, 7) == "UnoMeja" and d.Parent ~= folder then table.insert(found, d) end
	end
	for _, m in ipairs(found) do
		if m:IsA("Model") or m:IsA("Folder") then
			listButton(tables, m.Name, function()
				local target = m:IsA("Model") and m or m:FindFirstChildWhichIsA("Model", true)
				if target and target.Parent then teleport(target:GetPivot() + Vector3.new(0, 6, 0)) else say("meja belum ke-load") end
			end)
		end
	end
	say(#found .. " area ketemu")
end)

---------------------------------------------------------------- Avatar & Emote
local pAva = page("Avatar")
local Catalog = safeRequire("ZelineCatalog", "Net")
local function catalog(name, ...)
	if not Catalog then say("sistem katalog gak kebuka"); return false end
	local ok, success, data = pcall(Catalog.Invoke, name, ...)
	if ok and success then say(name .. " berhasil"); return true, data end
	say(name .. " gagal: " .. tostring(ok and data or success)); return false
end

label(pAva, "Animation player")
local DanceData = safeRequire("Animations", "DanceModule")
local dances = DanceData and DanceData.Dances or {}
local track, animSpeed, wheel = nil, 1, {}
local function stopAnim() if track then track:Stop(.2); track:Destroy(); track = nil end end
local function playAnim(id)
	local h = hum(); if not h then return end
	local animator = h:FindFirstChildOfClass("Animator"); if not animator then return end
	stopAnim()
	local ok, t = pcall(function()
		return animator:LoadAnimation(new("Animation", { AnimationId = "rbxassetid://" .. id }, nil))
	end)
	if not ok then return say("animasi gagal dimuat") end
	track = t; t.Priority = Enum.AnimationPriority.Action4; t.Looped = true; t:Play(.2); t:AdjustSpeed(animSpeed)
end
table.insert(cleanups, stopAnim)
action(pAva, "■ Stop animasi", stopAnim)
stepper(pAva, "Speed animasi %", 25, 300, 25, 100, function(v) animSpeed = v / 100; if track then track:AdjustSpeed(animSpeed) end end)
local animSearch = input(pAva, "cari dance... (" .. #dances .. ")")
local alist = container(pAva)
local ring = new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(300, 300),
	BackgroundTransparency = 1, Visible = false }, gui)
local function drawWheel()
	clear(ring)
	local close = button(ring, "✕", UDim2.fromOffset(52, 52)); close.Position = UDim2.fromOffset(124, 124); outline(close)
	close.Activated:Connect(function() ring.Visible = false end)
	for i = 1, 8 do
		local d, a = wheel[i] or dances[i], (i - 1) / 8 * math.pi * 2 - math.pi / 2
		if d then
			local b = button(ring, d[1], UDim2.fromOffset(78, 58)); b.TextWrapped = true; b.TextSize = 11; outline(b)
			b.Position = UDim2.fromOffset(111 + math.cos(a) * 110, 121 + math.sin(a) * 110)
			b.Activated:Connect(function() playAnim(d[2]); ring.Visible = false end)
		end
	end
end
local function toggleWheel() if not ring.Visible then drawWheel() end; ring.Visible = not ring.Visible end
local lastPlayed
local function drawDances()
	clear(alist)
	local q, n = animSearch.Text:lower(), 0
	for _, d in ipairs(dances) do
		if d[1]:lower():find(q, 1, true) then
			n += 1
			listButton(alist, "▶  " .. d[1], function() lastPlayed = d; playAnim(d[2]) end)
			if n >= 8 then break end
		end
	end
end
bind(animSearch:GetPropertyChangedSignal("Text"), drawDances)
local slot = 0
action(pAva, "★ Simpan dance terakhir ke wheel", function()
	if not lastPlayed then return say("mainkan satu dance dulu") end
	slot = slot % 8 + 1; wheel[slot] = lastPlayed; say(lastPlayed[1] .. " → slot " .. slot)
end)

label(pAva, "Avatar catalog")
local idBox = input(pAva, "Asset ID / Bundle ID")
local function assetId()
	local n = tonumber(idBox.Text)
	if n and n >= 1 and n % 1 == 0 then return n end
	say("ID harus angka")
end
action(pAva, "Pakai item", function() local n = assetId(); if n then catalog("Avatar/Wear", n) end end)
action(pAva, "Pakai bundle", function() local n = assetId(); if n then catalog("Avatar/WearBundle", n) end end)
action(pAva, "Lepas item", function() local n = assetId(); if n then catalog("Avatar/Remove", n) end end)
action(pAva, "Reset avatar", function() catalog("Avatar/Reset") end)

label(pAva, "Outfit controller")
local outfits = container(pAva)
local function loadOutfits()
	local ok, list = catalog("Outfit/List")
	if not ok or type(list) ~= "table" then return end
	clear(outfits)
	for i, o in ipairs(list) do
		listButton(outfits, o.Name or ("Outfit " .. i), function() catalog("Outfit/Wear", o.Id) end)
	end
end
action(pAva, "Muat outfit tersimpan", loadOutfits)
action(pAva, "Simpan outfit sekarang", function() if catalog("Outfit/Save", "") then task.wait(1); loadOutfits() end end)

label(pAva, "Ganti skin (cuma keliatan di layarmu)")
local SKIN = { "Shirt", "Pants", "ShirtGraphic", "BodyColors" }
local backup, backupChar
local function skinItems(c)
	local out = {}
	for _, x in ipairs(c:GetChildren()) do if table.find(SKIN, x.ClassName) then table.insert(out, x) end end
	return out
end
local function wearSkin(items)
	for _, x in ipairs(skinItems(char())) do x:Destroy() end
	for _, x in ipairs(items) do x:Clone().Parent = char() end
end
local function restoreSkin()
	if backup and backupChar == char() and char() then wearSkin(backup) end
	backup, backupChar = nil, nil
end
table.insert(cleanups, restoreSkin)
action(pAva, "Salin skin target (tab Pemain)", function()
	local other = selected and selected.Character
	if not (other and char()) then return say("pilih target dulu") end
	if backupChar ~= char() then
		backup, backupChar = {}, char()
		for _, x in ipairs(skinItems(char())) do table.insert(backup, x:Clone()) end
	end
	wearSkin(skinItems(other))
end)
action(pAva, "Balikin skin asli", restoreSkin)

---------------------------------------------------------------- Tombol & siklus hidup
local function floating(t, y, fn)
	local b = button(gui, t, UDim2.fromOffset(42, 42), fn); b.Position = UDim2.new(0, 10, .4, y); b.TextSize = 18; outline(b)
end
floating("◎", 50, toggleWheel)
bind(UIS.InputBegan, function(i, processed)
	if processed then return end
	if i.KeyCode == Enum.KeyCode.RightShift then win.Visible = not win.Visible
	elseif i.KeyCode == Enum.KeyCode.G then toggleWheel() end
end)
bind(LP.CharacterAdded, function()
	track, anchored = nil, nil
	if flying then setFly(false) end
	if freecam then setFree(false) end
end)

local function unload()
	if not alive then return end
	alive = false
	for _, fn in ipairs(cleanups) do pcall(fn) end
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	clearEsp()
	gui:Destroy()
end
env.NYX_UNLOAD = unload
action(pMove, "✕ Tutup & bersihkan script", unload)

refresh(); drawDances()
pages.Gerak.Visible = true
tabs.Gerak.BackgroundColor3 = BLUE:Lerp(RED, .5)
