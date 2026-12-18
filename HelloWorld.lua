--// SUPER POTATO MODE - 60% GRAPHICS REMOVAL
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Terrain = Workspace:FindFirstChildOfClass("Terrain")

--// Hàm tối ưu hóa: xóa hoặc hạ cấp các thành phần đồ họa
local function Optimize(obj)
    if not obj then return end

    -- Xóa hiệu ứng hạt, vệt, chùm sáng, khói, lửa, tia lửa
    if obj:IsA("ParticleEmitter")
    or obj:IsA("Trail")
    or obj:IsA("Beam")
    or obj:IsA("Smoke")
    or obj:IsA("Fire")
    or obj:IsA("Sparkles") then
        obj:Destroy()

    -- Ẩn hiệu ứng nổ
    elseif obj:IsA("Explosion") then
        obj.Visible = false

    -- Hạ cấp MeshPart: xóa TextureID, chuyển thành nhựa phẳng, tắt phản chiếu và bóng đổ
    elseif obj:IsA("MeshPart") then
        obj.TextureID = ""
        obj.Material = Enum.Material.SmoothPlastic
        obj.Reflectance = 0
        obj.CastShadow = false

    -- Hạ cấp BasePart: chuyển thành nhựa phẳng, tắt phản chiếu và bóng đổ
    elseif obj:IsA("BasePart") then
        obj.Material = Enum.Material.SmoothPlastic
        obj.Reflectance = 0
        obj.CastShadow = false
    end
    -- Lưu ý: Decal và Texture được giữ lại (không xóa), đây là điểm khác biệt so với phiên bản 70%
end

--// Quét và tối ưu hóa tất cả đối tượng trong Workspace
local function InitialScan()
    local list = Workspace:GetDescendants()
    for i = 1, #list do
        Optimize(list[i])
        if i % 50 == 0 then
            task.wait() -- tránh gây lag một lần
        end
    end

    -- Tắt bóng đổ toàn cục và hiệu ứng ánh sáng
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.Brightness = 1
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0

    -- Xóa một phần hiệu ứng hậu kỳ (giữ lại ColorCorrectionEffect)
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("BlurEffect")
        or v:IsA("BloomEffect")
        or v:IsA("DepthOfFieldEffect")
        or v:IsA("SunRaysEffect") then
            v:Destroy()
        end
    end

    -- Tối ưu hóa mặt nước của Terrain
    if Terrain then
        Terrain.WaterWaveSize = 0
        Terrain.WaterWaveSpeed = 0
        Terrain.WaterReflectance = 0
        Terrain.WaterTransparency = 1
    end
end

--// Thực thi quét tối ưu hóa
InitialScan()

--// Tự động xử lý các đối tượng mới xuất hiện
Workspace.DescendantAdded:Connect(function(obj)
    task.defer(function()
        Optimize(obj)
    end)
end)

--// Hạ cấp chất lượng render của client (nếu được hỗ trợ)
pcall(function()
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

print("✅ Đã xóa khoảng 60% đồ họa và tối ưu hóa hoàn tất") 
