local screenGui = Instance.new("ScreenGui", game.Players.LocalPlayer:WaitForChild("PlayerGui"))
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 300, 0, 150)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -75)
mainFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true

local titleLabel = Instance.new("TextLabel", mainFrame)
titleLabel.Size = UDim2.new(1, -30, 0, 30)
titleLabel.Text = "Catalog to Animation ID Converter"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 18
titleLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left

local minimizeButton = Instance.new("TextButton", mainFrame)
minimizeButton.Size = UDim2.new(0, 30, 0, 30)
minimizeButton.Position = UDim2.new(1, -30, 0, 0)
minimizeButton.Text = "-"
minimizeButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeButton.Font = Enum.Font.SourceSansBold
minimizeButton.TextSize = 18

local contentFrame = Instance.new("Frame", mainFrame)
contentFrame.Size = UDim2.new(1, 0, 1, -30)
contentFrame.Position = UDim2.new(0, 0, 0, 30)
contentFrame.BackgroundTransparency = 1

local catalogIdInput = Instance.new("TextBox", contentFrame)
catalogIdInput.Size = UDim2.new(0.9, 0, 0, 30)
catalogIdInput.Position = UDim2.new(0.05, 0, 0, 10)
catalogIdInput.PlaceholderText = "Enter Catalog ID"
catalogIdInput.Font = Enum.Font.SourceSans
catalogIdInput.TextSize = 14

local convertButton = Instance.new("TextButton", contentFrame)
convertButton.Size = UDim2.new(0.4, 0, 0, 30)
convertButton.Position = UDim2.new(0.05, 0, 0, 50)
convertButton.Text = "Convert"
convertButton.BackgroundColor3 = Color3.fromRGB(85, 85, 85)
convertButton.TextColor3 = Color3.fromRGB(255, 255, 255)
convertButton.Font = Enum.Font.SourceSansBold

local animationIdOutput = Instance.new("TextLabel", contentFrame)
animationIdOutput.Size = UDim2.new(0.9, 0, 0, 30)
animationIdOutput.Position = UDim2.new(0.05, 0, 0, 90)
animationIdOutput.Text = "Animation ID will appear here"
animationIdOutput.TextColor3 = Color3.fromRGB(200, 200, 200)
animationIdOutput.Font = Enum.Font.SourceSans
animationIdOutput.TextSize = 14
animationIdOutput.TextXAlignment = Enum.TextXAlignment.Left

local copyButton = Instance.new("TextButton", contentFrame)
copyButton.Size = UDim2.new(0.4, 0, 0, 30)
copyButton.Position = UDim2.new(0.55, 0, 0, 50)
copyButton.Text = "Copy ID"
copyButton.BackgroundColor3 = Color3.fromRGB(85, 85, 85)
copyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
copyButton.Font = Enum.Font.SourceSansBold
copyButton.Visible = false

local minimized = false
minimizeButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    contentFrame.Visible = not minimized
    minimizeButton.Text = minimized and "+" or "-"
end)

local HttpService = game:GetService("HttpService")

convertButton.MouseButton1Click:Connect(function()
    local catalogId = tonumber(catalogIdInput.Text)
    if not catalogId then
        animationIdOutput.Text = "Invalid Catalog ID"
        copyButton.Visible = false
        return
    end

    local url = ("https://assetdelivery.roblox.com/v1/asset/?id=%s"):format(catalogId)
    local success, data = pcall(function()
        return game:HttpGet(url)
    end)

    if success and data then
        local foundAnimationId = nil
        for animId in string.gmatch(data, 'rbxassetid://(%d+)') do
            foundAnimationId = "rbxassetid://"..animId
            break
        end

        if foundAnimationId then
            animationIdOutput.Text = foundAnimationId
            copyButton.Visible = true
        else
            animationIdOutput.Text = "No Animation ID found"
            copyButton.Visible = false
        end
    else
        animationIdOutput.Text = "Failed to fetch asset data"
        copyButton.Visible = false
    end
end)

copyButton.MouseButton1Click:Connect(function()
    if animationIdOutput.Text and animationIdOutput.Text:find("rbxassetid://") then
        setclipboard(animationIdOutput.Text)
        copyButton.Text = "Copied!"
        task.wait(1.5)
        copyButton.Text = "Copy ID"
    end
end)
