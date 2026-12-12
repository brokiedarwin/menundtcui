-- Setup
makefolder("edge_ui_library")

-- Variables
local players = game:GetService("Players")
local tween_service = game:GetService("TweenService")
local user_input_service = game:GetService("UserInputService")
local core_gui = game:GetService("CoreGui")
local local_player = players.LocalPlayer

local mouse = {X = 0, Y = 0}
mouse.Move = {connects = {}}
function mouse.Move:Connect(fn)
	local i = #self.connects + 1
	self.connects[i] = fn
	return {Disconnect = function()
		self.connects[i] = nil
	end}
end
function mouse.Move:Fire()
	for _, fn in pairs(self.connects) do
		task.spawn(function() pcall(fn) end)
	end
end

user_input_service.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local p = input.Position
		mouse.X, mouse.Y = p.X, p.Y
		mouse.Move:Fire()
	end
end)

if not getgenv().color_scheme then
	getgenv().color_schemes = {
		white_blue = {
			dark_color = Color3.fromRGB(0, 78, 152),
			dark_hover_color = Color3.fromRGB(0, 65, 125),
			background_color = Color3.fromRGB(235, 235, 235),
			section_background_color = Color3.fromRGB(192, 192, 192),
			misc_elements_color = Color3.fromRGB(235, 235, 235),
			elements_color = Color3.fromRGB(58, 110, 165),
			elements_hover_color = Color3.fromRGB(49, 94, 139),
			enabled_color = Color3.fromRGB(255, 103, 0),
			enabled_hover_color = Color3.fromRGB(221, 88, 0),
			scroll_bar_color = Color3.fromRGB(0, 0, 0)
		}
	}
	getgenv().color_scheme = getgenv().color_schemes.white_blue
end

local function create_window()
	local window_functions = {}
	local tabs = 0
	window_functions.window_name = math.random(1, 3e8)

	local last_file = "edge_ui_library/last_window_name_" .. local_player.Name .. ".txt"
	if isfile(last_file) then
		local last_name = readfile(last_file)
		if core_gui:FindFirstChild(last_name) and last_name ~= window_functions.window_name then
			core_gui[last_name]:Destroy()
		end
	end
	writefile(last_file, window_functions.window_name)

	local edge_ui_library = Instance.new("ScreenGui")
	edge_ui_library.IgnoreGuiInset = true
	edge_ui_library.ResetOnSpawn = false
	edge_ui_library.Name = window_functions.window_name
	edge_ui_library.Parent = core_gui
	if syn and syn.protect_gui then syn.protect_gui(edge_ui_library) end

	function window_functions.new_tab(tab_name)
		local tab_functions = {}
		local auto_resize_enabled, tab_busy = false, false

		local tab_button = Instance.new("Frame")
		local tab_corner = Instance.new("UICorner")
		local tab_info = Instance.new("TextLabel")
		local tab_toggle = Instance.new("ImageButton")
		local tab_content = Instance.new("Frame")
		local content_corner = Instance.new("UICorner")
		local scroll = Instance.new("ScrollingFrame")
		local list = Instance.new("UIListLayout")

		tab_button.BackgroundColor3 = getgenv().color_scheme.dark_color
		tab_button.BorderSizePixel = 0
		tab_button.Position = UDim2.new(0.0645833313, tabs * 240, 0.0851851851, 0)
		tab_button.Size = UDim2.new(0, 230, 0, 34)
		tab_button.ZIndex = 2 + tabs
		tab_button.Parent = edge_ui_library
		tab_corner.Parent = tab_button

		tab_info.BackgroundTransparency = 1
		tab_info.BorderSizePixel = 0
		tab_info.Position = UDim2.new(0.03, 0, 0.206, 0)
		tab_info.Size = UDim2.new(0.730434775, 0, 0.6, 0)
		tab_info.ZIndex = 2 + tabs
		tab_info.Font = Enum.Font.Gotham
		tab_info.TextColor3 = getgenv().color_scheme.misc_elements_color
		tab_info.TextScaled = true
		tab_info.TextSize = 14
		tab_info.TextWrapped = true
		tab_info.TextXAlignment = Enum.TextXAlignment.Left
		tab_info.Text = tab_name
		tab_info.Parent = tab_button

		tab_toggle.BackgroundTransparency = 1
		tab_toggle.BorderSizePixel = 0
		tab_toggle.Position = UDim2.new(0.88, 0, 0.125, 0)
		tab_toggle.Size = UDim2.new(0.111086987, 0, 0.75, 0)
		tab_toggle.ZIndex = 2 + tabs
		tab_toggle.Image = "rbxassetid://3926305904"
		tab_toggle.ImageColor3 = getgenv().color_scheme.misc_elements_color
		tab_toggle.ImageRectOffset = Vector2.new(404, 283)
		tab_toggle.ImageRectSize = Vector2.new(36, 36)
		tab_toggle.Parent = tab_button

		tab_content.BackgroundColor3 = getgenv().color_scheme.background_color
		tab_content.BorderSizePixel = 0
		tab_content.Position = UDim2.new(0, 0, 0.125, 0)
		tab_content.Size = UDim2.new(1, 0, 0, 0)
		tab_content.ZIndex = 1 + tabs
		tab_content.ClipsDescendants = true
		tab_content.Parent = tab_button
		content_corner.Parent = tab_content

		scroll.Active = true
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.Position = UDim2.new(0, 0, 0, 36)
		scroll.Size = UDim2.new(1, 0, 1, 0)
		scroll.ScrollBarThickness = 5
		scroll.ScrollBarImageColor3 = getgenv().color_scheme.scroll_bar_color
		scroll.CanvasSize = UDim2.fromOffset(0, 0)
		scroll.ZIndex = 2 + tabs
		scroll.Parent = tab_content

		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, 7)
		list.Parent = scroll

		tab_button.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin then
				local start_pos = tab_button.Position
				local move_conn
				move_conn = mouse.Move:Connect(function()
					local dx, dy = mouse.X - input.Position.X, mouse.Y - input.Position.Y
					tween_service:Create(tab_button, TweenInfo.new(0.035, Enum.EasingStyle.Linear), {Position = start_pos + UDim2.fromOffset(dx, dy)}):Play()
				end)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End and move_conn then
						move_conn:Disconnect()
						move_conn = nil
					end
				end)
			end
		end)

		list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			if auto_resize_enabled then
				local h = math.clamp(list.AbsoluteContentSize.Y + 42, 0, 780)
				tab_content.Size = UDim2.new(1, 0, 0, h)
				scroll.CanvasSize = (h == 780) and UDim2.fromOffset(0, list.AbsoluteContentSize.Y + 42) or UDim2.fromOffset(0, 0)
			end
		end)

		tab_toggle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and not tab_busy then
				tab_busy = true
				if tab_content.Size.Y.Offset == 0 then
					tween_service:Create(tab_toggle, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {Rotation = 180}):Play()
					tween_service:Create(tab_content, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						Size = UDim2.new(1, 0, 0, math.clamp(list.AbsoluteContentSize.Y + 42, 0, 780))
					}):Play()
					task.delay(0.35, function() auto_resize_enabled = true end)
				else
					auto_resize_enabled = false
					tween_service:Create(tab_toggle, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {Rotation = 0}):Play()
					tween_service:Create(tab_content, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)}):Play()
				end
				task.delay(0.5, function() tab_busy = false end)
			end
		end)

		tabs += 1

		local function hover(frame)
			frame.MouseEnter:Connect(function()
				if not frame:GetAttribute("hover_effect_locked") then
					tween_service:Create(frame, TweenInfo.new(0.1, Enum.EasingStyle.Sine), {BackgroundColor3 = frame:GetAttribute("hover_color")}):Play()
				end
			end)
			frame.MouseLeave:Connect(function()
				if not frame:GetAttribute("hover_effect_locked") then
					tween_service:Create(frame, TweenInfo.new(0.1, Enum.EasingStyle.Sine), {BackgroundColor3 = frame:GetAttribute("color")}):Play()
				end
			end)
		end

		function tab_functions.new_section(section_name)
			local section_functions = {}
			local auto_resize_enabled_s, section_busy = false, false

			local section_button = Instance.new("Frame")
			local section_corner = Instance.new("UICorner")
			local section_info = Instance.new("TextLabel")
			local section_toggle = Instance.new("ImageButton")
			local section_content = Instance.new("Frame")
			local section_list = Instance.new("UIListLayout")
			local section_pad = Instance.new("UIPadding")
			local section_content_corner = Instance.new("UICorner")

			section_button.BackgroundColor3 = getgenv().color_scheme.elements_color
			section_button.BorderSizePixel = 0
			section_button.Position = UDim2.new(0.0217391308, 0, 0, 0)
			section_button.Size = UDim2.new(0, 220, 0, 30)
			section_button.ZIndex = 1 + tabs
			section_button.Parent = scroll
			section_button:SetAttribute("color", section_button.BackgroundColor3)
			section_button:SetAttribute("hover_color", getgenv().color_scheme.elements_hover_color)
			hover(section_button)
			section_corner.Parent = section_button

			section_info.BackgroundTransparency = 1
			section_info.BorderSizePixel = 0
			section_info.Position = UDim2.new(0.03, 0, 0.206, 0)
			section_info.Size = UDim2.new(0.730434775, 0, 0.6, 0)
			section_info.Font = Enum.Font.Gotham
			section_info.TextColor3 = getgenv().color_scheme.misc_elements_color
			section_info.TextScaled = true
			section_info.ZIndex = 1 + tabs
			section_info.TextSize = 14
			section_info.TextWrapped = true
			section_info.TextXAlignment = Enum.TextXAlignment.Left
			section_info.Text = section_name
			section_info.Parent = section_button

			section_toggle.BackgroundTransparency = 1
			section_toggle.BorderSizePixel = 0
			section_toggle.Position = UDim2.new(0.871, 0, 0.0583333299, 0)
			section_toggle.Size = UDim2.new(0.12, 0, 0.88, 0)
			section_toggle.Image = "rbxassetid://3926305904"
			section_toggle.ZIndex = 1 + tabs
			section_toggle.ImageColor3 = getgenv().color_scheme.misc_elements_color
			section_toggle.ImageRectOffset = Vector2.new(404, 283)
			section_toggle.ImageRectSize = Vector2.new(36, 36)
			section_toggle.Parent = section_button

			section_content.BackgroundColor3 = getgenv().color_scheme.section_background_color
			section_content.BorderSizePixel = 0
			section_content.Position = UDim2.new(0.0217391308, 0, 0.120521173, 0)
			section_content.Size = UDim2.new(0, 220, 0, 0)
			section_content.Visible = false
			section_content.ZIndex = 1 + tabs
			section_content.ClipsDescendants = true
			section_content.Parent = scroll

			section_list.HorizontalAlignment = Enum.HorizontalAlignment.Center
			section_list.SortOrder = Enum.SortOrder.LayoutOrder
			section_list.Padding = UDim.new(0, 7)
			section_list.Parent = section_content
			section_pad.PaddingTop = UDim.new(0, 4)
			section_pad.Parent = section_content
			section_content_corner.CornerRadius = UDim.new(0, 5)
			section_content_corner.Parent = section_content

			section_list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				if auto_resize_enabled_s then
					section_content.Size = UDim2.fromOffset(section_content.Size.X.Offset, section_list.AbsoluteContentSize.Y + 8)
				end
			end)

			for _, v in ipairs({section_button, section_toggle}) do
				v.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and not section_busy then
						local speed = 0.25 * math.clamp(section_list.AbsoluteContentSize.Y / 266, 1, 1.5)
						section_busy = true
						if not section_content.Visible then
							section_content.BackgroundTransparency = 0
							for _, child in ipairs(section_content:GetChildren()) do
								if child:IsA("Frame") and (not child:GetAttribute("content") or child:GetAttribute("content_open")) then
									child.Visible = true
								end
							end
							section_content.Visible = true
							tween_service:Create(section_toggle, TweenInfo.new(speed, Enum.EasingStyle.Sine), {Rotation = 180}):Play()
							tween_service:Create(section_content, TweenInfo.new(speed, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
								Size = UDim2.fromOffset(section_content.Size.X.Offset, section_list.AbsoluteContentSize.Y + 8)
							}):Play()
							task.delay(speed, function() auto_resize_enabled_s = true end)
						else
							auto_resize_enabled_s = false
							tween_service:Create(section_toggle, TweenInfo.new(speed, Enum.EasingStyle.Sine), {Rotation = 0}):Play()
							tween_service:Create(section_content, TweenInfo.new(speed, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
								Size = UDim2.fromOffset(section_content.Size.X.Offset, -7)
							}):Play()
							local anti_jitter
							anti_jitter = section_content:GetPropertyChangedSignal("Size"):Connect(function()
								if section_content.Size.Y.Offset <= 0 then
									section_content.BackgroundTransparency = 1
									for _, child in ipairs(section_content:GetChildren()) do
										if child:IsA("Frame") then child.Visible = false end
									end
								end
							end)
							task.delay(speed, function()
								if anti_jitter then anti_jitter:Disconnect() end
								section_content.Visible = false
								section_content.Size = UDim2.fromOffset(section_content.Size.X.Offset, 0)
							end)
						end
						task.delay(speed, function() section_busy = false end)
					end
				end)
			end
			function section_functions.new_button(button_info, callback)
				local button_busy = false
				local button = Instance.new("Frame")
				local label = Instance.new("TextLabel")
				local corner = Instance.new("UICorner")

				button.BackgroundColor3 = getgenv().color_scheme.elements_color
				button.BorderColor3 = Color3.fromRGB(27, 42, 53)
				button.Size = UDim2.new(0, 212, 0, 23)
				button.BorderSizePixel = 0
				button.ClipsDescendants = true
				button.ZIndex = 1 + tabs
				button.Parent = section_content
				button:SetAttribute("color", button.BackgroundColor3)
				button:SetAttribute("hover_color", getgenv().color_scheme.elements_hover_color)
				hover(button)
				corner.CornerRadius = UDim.new(0, 5)
				corner.Parent = button

				label.BackgroundTransparency = 1
				label.Position = UDim2.new(0, 0, 0.15, 0)
				label.Size = UDim2.new(1, 0, 0.7, 0)
				label.Font = Enum.Font.Gotham
				label.TextColor3 = getgenv().color_scheme.misc_elements_color
				label.TextScaled = true
				label.TextSize = 14
				label.TextWrapped = true
				label.ZIndex = 1 + tabs
				label.Text = button_info
				label.Parent = button

				button.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and not button_busy and not section_busy and not tab_busy then
						button_busy = true
						callback()
						tween_service:Create(button, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {Size = UDim2.fromOffset(0, 23)}):Play()
						tween_service:Create(label, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {TextTransparency = 1}):Play()
						task.delay(0.3, function()
							tween_service:Create(button, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(212, 23)}):Play()
							tween_service:Create(label, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
							task.delay(0.3, function() button_busy = false end)
						end)
					end
				end)
			end

			function section_functions.new_toggle(toggle_info, callback)
				local state, toggle_busy = false, false
				local toggle = Instance.new("Frame")
				local enabled = Instance.new("ImageButton")
				local disabled = Instance.new("ImageButton")
				local label = Instance.new("TextLabel")
				local corner = Instance.new("UICorner")

				toggle.BackgroundColor3 = getgenv().color_scheme.elements_color
				toggle.BorderColor3 = Color3.fromRGB(27, 42, 53)
				toggle.BorderSizePixel = 0
				toggle.ZIndex = 1 + tabs
				toggle.Position = UDim2.new(0, 0, 0.854922295, 0)
				toggle.Size = UDim2.new(0, 212, 0, 26)
				toggle.Parent = section_content
				toggle:SetAttribute("color", toggle.BackgroundColor3)
				toggle:SetAttribute("hover_color", getgenv().color_scheme.elements_hover_color)
				hover(toggle)
				corner.CornerRadius = UDim.new(0, 5)
				corner.Parent = toggle

				enabled.BackgroundTransparency = 1
				enabled.Position = UDim2.new(0.895, 0, 0.125, 0)
				enabled.Size = UDim2.new(0.09, 0, 0.75, 0)
				enabled.ZIndex = 1 + tabs
				enabled.Image = "rbxassetid://3926309567"
				enabled.ImageColor3 = getgenv().color_scheme.enabled_color
				enabled.ImageRectOffset = Vector2.new(784, 420)
				enabled.ImageRectSize = Vector2.new(48, 48)
				enabled.ImageTransparency = 1
				enabled.Parent = toggle

				disabled.BackgroundTransparency = 1
				disabled.BorderSizePixel = 0
				disabled.Position = UDim2.new(0.89, 0, 0.125, 0)
				disabled.Size = UDim2.new(0.094, 0, 0.75, 0)
				disabled.ZIndex = 1 + tabs
				disabled.Image = "rbxassetid://3926309567"
				disabled.ImageColor3 = getgenv().color_scheme.misc_elements_color
				disabled.ImageRectOffset = Vector2.new(628, 420)
				disabled.ImageRectSize = Vector2.new(48, 48)
				disabled.Parent = toggle

				label.BackgroundTransparency = 1
				label.Position = UDim2.new(0.0333367847, 0, 0.183, 0)
				label.Size = UDim2.new(0.809493423, 0, 0.633, 0)
				label.ZIndex = 1 + tabs
				label.Font = Enum.Font.Gotham
				label.TextColor3 = getgenv().color_scheme.misc_elements_color
				label.TextScaled = true
				label.TextSize = 14
				label.TextWrapped = true
				label.Text = toggle_info
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.Parent = toggle

				for _, v in ipairs({toggle, disabled, enabled}) do
					v.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and not toggle_busy and not section_busy and not tab_busy then
							state = not state
							callback(state)
							tween_service:Create(disabled, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {ImageTransparency = state and 1 or 0}):Play()
							tween_service:Create(enabled, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {ImageTransparency = state and 0 or 1}):Play()
						end
					end)
				end
			end

			function section_functions.new_text_box(text_box_info, callback)
				local text_box = Instance.new("Frame")
				local label = Instance.new("TextLabel")
				local corner = Instance.new("UICorner")
				local box_frame = Instance.new("Frame")
				local box = Instance.new("TextBox")
				local box_corner = Instance.new("UICorner")

				text_box.BackgroundColor3 = getgenv().color_scheme.elements_color
				text_box.BorderColor3 = Color3.fromRGB(27, 42, 53)
				text_box.BorderSizePixel = 0
				text_box.ZIndex = 1 + tabs
				text_box.Position = UDim2.new(0, 0, 0.683937848, 0)
				text_box.Size = UDim2.new(0, 212, 0, 26)
				text_box.Parent = section_content
				corner.CornerRadius = UDim.new(0, 5)
				corner.Parent = text_box

				label.BackgroundTransparency = 1
				label.Position = UDim2.new(0.0333367772, 0, 0.183, 0)
				label.Size = UDim2.new(0.477663189, 0, 0.633, 0)
				label.ZIndex = 1 + tabs
				label.Font = Enum.Font.Gotham
				label.TextColor3 = getgenv().color_scheme.misc_elements_color
				label.TextScaled = true
				label.TextSize = 14
				label.Text = text_box_info
				label.TextWrapped = true
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.Parent = text_box

				box_frame.BackgroundColor3 = getgenv().color_scheme.dark_color
				box_frame.Position = UDim2.new(0.511, 0, 0.100000232, 0)
				box_frame.Size = UDim2.new(0.478, 0, 0.82, 0)
				box_frame.ZIndex = 1 + tabs
				box_frame.Parent = text_box
				box_corner.CornerRadius = UDim.new(0, 5)
				box_corner.Parent = box_frame

				box.BackgroundTransparency = 1
				box.Position = UDim2.new(0.0323472507, 0, 0.151, 0)
				box.Size = UDim2.new(0.937, 0, 0.698, 0)
				box.ClearTextOnFocus = false
				box.Font = Enum.Font.Gotham
				box.PlaceholderColor3 = Color3.fromRGB(235, 235, 235)
				box.Text = ""
				box.TextColor3 = getgenv().color_scheme.misc_elements_color
				box.TextScaled = true
				box.TextSize = 14
				box.ZIndex = 1 + tabs
				box.TextWrapped = true
				box.Parent = box_frame

				box.Focused:Connect(function()
					tween_service:Create(box_frame, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {BackgroundColor3 = getgenv().color_scheme.enabled_color}):Play()
				end)
				box.FocusLost:Connect(function(enter_pressed)
					if enter_pressed then
						callback(box.Text)
						tween_service:Create(box_frame, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {BackgroundColor3 = getgenv().color_scheme.dark_color}):Play()
					end
				end)
			end

			function section_functions.new_key_bind(key_bind_info, key, callback)
				assert(key and type(key) == "string", "Incorrect key type")
				local busy = false
				local key_bind = Instance.new("Frame")
				local info_label = Instance.new("TextLabel")
				local corner = Instance.new("UICorner")
				local key_label = Instance.new("TextLabel")

				key_bind.BackgroundColor3 = getgenv().color_scheme.elements_color
				key_bind.BorderColor3 = Color3.fromRGB(27, 42, 53)
				key_bind.BorderSizePixel = 0
				key_bind.ZIndex = 1 + tabs
				key_bind.Position = UDim2.new(0, 0, 0.15544042, 0)
				key_bind.Size = UDim2.new(0, 212, 0, 26)
				key_bind.Parent = section_content
				key_bind:SetAttribute("color", key_bind.BackgroundColor3)
				key_bind:SetAttribute("hover_color", getgenv().color_scheme.elements_hover_color)
				hover(key_bind)
				corner.CornerRadius = UDim.new(0, 5)
				corner.Parent = key_bind

				info_label.BackgroundTransparency = 1
				info_label.Position = UDim2.new(0.0333367772, 0, 0.183, 0)
				info_label.Size = UDim2.new(0.477663189, 0, 0.633, 0)
				info_label.ZIndex = 1 + tabs
				info_label.Font = Enum.Font.Gotham
				info_label.Text = key_bind_info
				info_label.TextColor3 = getgenv().color_scheme.misc_elements_color
				info_label.TextScaled = true
				info_label.TextSize = 14
				info_label.TextWrapped = true
				info_label.TextXAlignment = Enum.TextXAlignment.Left
				info_label.Parent = key_bind

				key_label.BackgroundTransparency = 1
				key_label.Position = UDim2.new(0.511, 0, 0.183, 0)
				key_label.Size = UDim2.new(0.460844964, 0, 0.633, 0)
				key_label.ZIndex = 1 + tabs
				key_label.Font = Enum.Font.Gotham
				key_label.TextColor3 = getgenv().color_scheme.misc_elements_color
				key_label.TextScaled = true
				key_label.TextSize = 14
				key_label.TextWrapped = true
				key_label.Text = key
				key_label.TextXAlignment = Enum.TextXAlignment.Right
				key_label.Parent = key_bind

				key_bind.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and not busy and not section_busy and not tab_busy then
						key_bind:SetAttribute("hover_effect_locked", true)
						busy = true
						tween_service:Create(key_bind, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {BackgroundColor3 = getgenv().color_scheme.enabled_color}):Play()
					end
				end)

				user_input_service.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.Keyboard then
						if not busy and input.KeyCode.Name == key_label.Text then
							callback(key_label.Text)
						elseif busy then
							key_label.Text = input.KeyCode.Name
							tween_service:Create(key_bind, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {BackgroundColor3 = getgenv().color_scheme.elements_color}):Play()
							busy = false
							key_bind:SetAttribute("hover_effect_locked", false)
						end
					end
				end)
			end

			function section_functions.new_slider(slider_info, min_value, max_value, callback)
				assert(min_value and max_value and type(min_value) == "number" and type(max_value) == "number", "Incorrect min_value or max_value")
				local slider = Instance.new("Frame")
				local info_label = Instance.new("TextLabel")
				local corner = Instance.new("UICorner")
				local value_label = Instance.new("TextLabel")
				local bar = Instance.new("Frame")
				local bar_corner = Instance.new("UICorner")
				local fill = Instance.new("Frame")
				local fill_corner = Instance.new("UICorner")

				slider.BackgroundColor3 = getgenv().color_scheme.elements_color
				slider.BorderColor3 = Color3.fromRGB(27, 42, 53)
				slider.BorderSizePixel = 0
				slider.ZIndex = 1 + tabs
				slider.Position = UDim2.new(0, 0, 0.326424867, 0)
				slider.Size = UDim2.new(0, 212, 0, 32)
				slider.Parent = section_content
				slider:SetAttribute("color", slider.BackgroundColor3)
				slider:SetAttribute("hover_color", getgenv().color_scheme.elements_hover_color)
				hover(slider)
				corner.CornerRadius = UDim.new(0, 5)
				corner.Parent = slider

				info_label.BackgroundTransparency = 1
				info_label.Position = UDim2.new(0.0333367772, 0, 0.15, 0)
				info_label.Size = UDim2.new(0.477663219, 0, 0.517, 0)
				info_label.ZIndex = 1 + tabs
				info_label.Font = Enum.Font.Gotham
				info_label.TextColor3 = getgenv().color_scheme.misc_elements_color
				info_label.TextScaled = true
				info_label.TextSize = 14
				info_label.Text = slider_info
				info_label.TextWrapped = true
				info_label.TextXAlignment = Enum.TextXAlignment.Left
				info_label.Parent = slider

				value_label.BackgroundTransparency = 1
				value_label.Position = UDim2.new(0.511, 0, 0.15, 0)
				value_label.Size = UDim2.new(0.460844964, 0, 0.517, 0)
				value_label.ZIndex = 1 + tabs
				value_label.Font = Enum.Font.Gotham
				value_label.Text = tostring(min_value)
				value_label.TextColor3 = getgenv().color_scheme.misc_elements_color
				value_label.TextScaled = true
				value_label.TextSize = 14
				value_label.TextWrapped = true
				value_label.TextXAlignment = Enum.TextXAlignment.Right
				value_label.Parent = slider

				bar.BackgroundColor3 = getgenv().color_scheme.dark_color
				bar.BorderSizePixel = 0
				bar.Position = UDim2.new(0.0333369859, 0, 0.72, 0)
				bar.Size = UDim2.new(0.93963027, 0, 0.115, 0)
				bar.ZIndex = 1 + tabs
				bar.Parent = slider
				bar_corner.CornerRadius = UDim.new(0, 100)
				bar_corner.Parent = bar

				fill.BackgroundColor3 = getgenv().color_scheme.enabled_color
				fill.BorderSizePixel = 0
				fill.Size = UDim2.new(0, 0, 1, 0)
				fill.ZIndex = 1 + tabs
				fill.Parent = bar
				fill_corner.CornerRadius = UDim.new(0, 100)
				fill_corner.Parent = fill

				local function set_from_mouse()
					local delta = math.clamp((mouse.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
					local value = math.clamp(math.floor(min_value + delta * (max_value - min_value) + 0.5), min_value, max_value)
					value_label.Text = tostring(value)
					tween_service:Create(fill, TweenInfo.new(0.04, Enum.EasingStyle.Linear), {Size = UDim2.fromScale(delta, 1)}):Play()
					callback(value)
				end

				slider.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin then
						set_from_mouse()
						local move_conn = mouse.Move:Connect(set_from_mouse)
						input.Changed:Connect(function()
							if input.UserInputState == Enum.UserInputState.End and move_conn then
								move_conn:Disconnect()
							end
						end)
					end
				end)
			end
			local function make_dropdown(dropdown_info, array, callback, multi)
				assert((type(array) == "table" and #array > 0) or (type(array) == "function"), "Incorrect table type")
				local busy, selected, selected_list = false, nil, {}

				local dropdown = Instance.new("Frame")
				local corner = Instance.new("UICorner")
				local icon = Instance.new("ImageButton")
				local label = Instance.new("TextLabel")
				local content = Instance.new("Frame")
				local content_corner = Instance.new("UICorner")
				local layout = Instance.new("UIListLayout")

				dropdown.BackgroundColor3 = getgenv().color_scheme.elements_color
				dropdown.BorderColor3 = Color3.fromRGB(27, 42, 53)
				dropdown.Position = UDim2.new(0, 0, 0.528497398, 0)
				dropdown.Size = UDim2.new(0, 212, 0, 23)
				dropdown.ZIndex = 1 + tabs
				dropdown.Parent = section_content
				dropdown:SetAttribute("color", dropdown.BackgroundColor3)
				dropdown:SetAttribute("hover_color", getgenv().color_scheme.elements_hover_color)
				hover(dropdown)
				corner.CornerRadius = UDim.new(0, 5)
				corner.Parent = dropdown

				icon.BackgroundTransparency = 1
				icon.BorderSizePixel = 0
				icon.Position = UDim2.new(0.885, 0, 0, 0)
				icon.Size = UDim2.new(0.11, 0, 1, 0)
				icon.ZIndex = 1 + tabs
				icon.Image = "rbxassetid://3926305904"
				icon.ImageColor3 = getgenv().color_scheme.misc_elements_color
				icon.ImageRectOffset = Vector2.new(404, 283)
				icon.ImageRectSize = Vector2.new(36, 36)
				icon.Parent = dropdown

				label.BackgroundTransparency = 1
				label.Position = UDim2.new(0.033, 0, 0.15, 0)
				label.Size = UDim2.new(0.772727251, 0, 0.7, 0)
				label.ZIndex = 1 + tabs
				label.Font = Enum.Font.Gotham
				label.TextColor3 = getgenv().color_scheme.misc_elements_color
				label.TextScaled = true
				label.TextSize = 14
				label.Text = dropdown_info
				label.TextWrapped = true
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.Parent = dropdown

				content.BackgroundColor3 = getgenv().color_scheme.elements_color
				content.BorderColor3 = Color3.fromRGB(27, 42, 53)
				content.Position = UDim2.new(0.0181818176, 0, 0.461538464, 0)
				content.Size = UDim2.new(0, 212, 0, 0)
				content.BorderSizePixel = 0
				content.ZIndex = 1 + tabs
				content.ClipsDescendants = true
				content.Visible = false
				content.Parent = section_content
				content:SetAttribute("content", true)
				content:SetAttribute("content_open", false)
				content_corner.CornerRadius = UDim.new(0, 5)
				content_corner.Parent = content

				layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
				layout.SortOrder = Enum.SortOrder.LayoutOrder
				layout.Padding = UDim.new(0, 5)
				layout.Parent = content

				local function change_state(state)
					busy = true
					local list_now = (type(array) == "function" and array() or array)
					local speed = math.clamp(0.25 * (layout.AbsoluteContentSize.Y / 72), 0, 0.75)
					if not state then
						tween_service:Create(icon, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {Rotation = 0}):Play()
						local dir = (#list_now < 3) and Enum.EasingDirection.Out or Enum.EasingDirection.In
						tween_service:Create(content, TweenInfo.new(0.25, Enum.EasingStyle.Sine, dir), {Size = UDim2.fromOffset(content.Size.X.Offset, -7)}):Play()
						local anti
						anti = content:GetPropertyChangedSignal("Size"):Connect(function()
							if content.Size.Y.Offset <= 0 then
								content.BackgroundTransparency = 1
								for _, child in ipairs(content:GetChildren()) do
									if child:IsA("Frame") then child.Visible = false end
								end
							end
						end)
						task.delay(speed, function()
							if anti then anti:Disconnect() end
							content:SetAttribute("content_open", false)
							content.Visible = false
							content.Size = UDim2.fromOffset(content.Size.X.Offset, 0)
							busy = false
						end)
					else
						content:SetAttribute("content_open", true)
						content.BackgroundTransparency = 0
						content.Visible = true
						tween_service:Create(icon, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {Rotation = 180}):Play()
						tween_service:Create(content, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
							Size = UDim2.fromOffset(content.Size.X.Offset, layout.AbsoluteContentSize.Y)
						}):Play()
						task.delay(speed, function() busy = false end)
					end
				end

				local function add_buttons(list_now)
					for _, child in ipairs(content:GetChildren()) do
						if child:IsA("Frame") then child:Destroy() end
					end
					for _, v in ipairs(list_now) do
						local btn = Instance.new("Frame")
						local txt = Instance.new("TextLabel")
						local bcorner = Instance.new("UICorner")
						local is_selected = multi and table.find(selected_list, v) or (selected == v)
						btn.Name = tostring(v)
						btn.BackgroundColor3 = is_selected and getgenv().color_scheme.enabled_color or getgenv().color_scheme.dark_color
						btn.BorderSizePixel = 0
						btn.Size = UDim2.new(0, 212, 0, 20)
						btn.ZIndex = 1 + tabs
						btn.Parent = content
						btn:SetAttribute("color", btn.BackgroundColor3)
						btn:SetAttribute("hover_color", (btn.BackgroundColor3 == getgenv().color_scheme.dark_color) and getgenv().color_scheme.dark_hover_color or (multi and getgenv().color_scheme.enabled_hover_color or getgenv().color_scheme.enabled_color))
						hover(btn)
						bcorner.CornerRadius = UDim.new(0, 5)
						bcorner.Parent = btn

						txt.BackgroundTransparency = 1
						txt.Position = UDim2.new(0, 0, 0.15, 0)
						txt.Size = UDim2.new(1, 0, 0.7, 0)
						txt.ZIndex = 1 + tabs
						txt.Font = Enum.Font.Gotham
						txt.TextColor3 = getgenv().color_scheme.misc_elements_color
						txt.TextScaled = true
						txt.Text = tostring(v)
						txt.TextSize = 14
						txt.TextWrapped = true
						txt.Parent = btn

						btn.InputBegan:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and not busy then
								if multi then
									local idx = table.find(selected_list, v)
									if idx then
										table.remove(selected_list, idx)
										btn:SetAttribute("color", getgenv().color_scheme.dark_color)
										btn:SetAttribute("hover_color", getgenv().color_scheme.dark_hover_color)
										tween_service:Create(btn, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {BackgroundColor3 = getgenv().color_scheme.dark_color}):Play()
									else
										table.insert(selected_list, v)
										btn:SetAttribute("color", getgenv().color_scheme.enabled_color)
										btn:SetAttribute("hover_color", getgenv().color_scheme.enabled_hover_color)
										tween_service:Create(btn, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {BackgroundColor3 = getgenv().color_scheme.enabled_color}):Play()
									end
									callback(selected_list)
								else
									local last = selected
									selected = (v ~= selected) and v or nil
									if selected then
										tween_service:Create(btn, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {BackgroundColor3 = getgenv().color_scheme.enabled_color}):Play()
										if last and content:FindFirstChild(tostring(last)) then
											tween_service:Create(content[tostring(last)], TweenInfo.new(0.25, Enum.EasingStyle.Sine), {BackgroundColor3 = getgenv().color_scheme.dark_color}):Play()
										end
									else
										tween_service:Create(btn, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {BackgroundColor3 = getgenv().color_scheme.dark_color}):Play()
									end
									callback(selected)
									change_state(false)
								end
							end
						end)
					end
				end

				for _, v in ipairs({dropdown, icon}) do
					v.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and not busy and not section_busy and not tab_busy then
							if not content.Visible then add_buttons(type(array) == "function" and array() or array) end
							change_state(not content.Visible)
						end
					end)
				end
			end

			function section_functions.new_dropdown(dropdown_info, array, callback)
				return make_dropdown(dropdown_info, array, callback, false)
			end
			function section_functions.new_dropdown2(dropdown_info, array, callback)
				return make_dropdown(dropdown_info, array, callback, true)
			end

			return section_functions
		end

		return tab_functions
	end

	return window_functions
end

return create_window()
