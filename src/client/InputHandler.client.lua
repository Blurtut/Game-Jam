local Handle = Tool:WaitForChild("Handle")
local UIS = game:GetService("UserInputService")

local Remote = Tool:WaitForChild("HeavyAttack")

UIS.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then 
		return 
	end
	
	if input.KeyCode == Enum.KeyCode.E then 
		Remote:FireServer()
	end
end)
