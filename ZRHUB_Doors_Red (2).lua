local ZR_Red = (function()
if getgenv().Library and type(getgenv().Library) == "table" and type(getgenv().Library.Exit) == "function" then
    pcall(function() getgenv().Library:Exit() end)
end

cloneref = cloneref or function(...) return ... end
local __zrfs = {}
isfolder = isfolder or function() return false end
makefolder = makefolder or function() end
isfile = isfile or function(p) return __zrfs[p] ~= nil end
writefile = writefile or function(p, c) __zrfs[p] = c end
readfile = readfile or function(p) return __zrfs[p] or "" end
delfile = delfile or function(p) __zrfs[p] = nil end
listfiles = listfiles or function() return {} end


local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local CoreGui = cloneref(game:GetService("CoreGui"))

gethui = gethui or function() return CoreGui end

local LocalPlayer = Players.LocalPlayer
local IsMobile = UserInputService.TouchEnabled or false
local GuiInset = GuiService:GetGuiInset().Y
local Mouse = cloneref(LocalPlayer:GetMouse())

local Library = { 
    Flags = { },
    MenuKeybind = tostring(Enum.KeyCode.X), -- has to be a string

    Directory = "ZRHUB_UI",
    Folders = {
        Assets = "/Assets",
        Configs = "/Configs",
        Themes = "/Themes"
    },

    FontSize = 12,

    Animation = {
        Time = 0.3,
        Style = "Quint",
        Direction = "Out"
    },

    TabAnimation = {
        Time = 1,
        Style = "Exponential",
        Direction = "Out"
    },

    ColorpickerAnimation = {
        Time = 0.55,
        Style = "Exponential",
        Direction = "Out"
    },

    NotifAnimation = {
        Time = 0.85,
        Style = "Exponential",
        Direction = "Out"
    },

    ZIndexOrder = {
        ["OptionHolder"] = 4,
        ["KeybindWindow"] = 4, -- burp
        ["ColorpickerWindow"] = 6
    },

    -- Ignore below
    Threads = { },
    Connections = { },
    SetFlags = { },

    ThemingStuff = { },
    ThemeMap = { },

    OpenFrames = { },

    Holder = nil,
    UnusedHolder = nil,

    Font = nil,

    Notifications = { },
    KeyList = nil,

    Theme = nil,
} do 
    Library.__index = Library

    local Flags = Library.Flags 
    local SetFlags = Library.SetFlags

    local Keys = {
        ["Unknown"]           = "Unknown",
        ["Backspace"]         = "Back",
        ["Tab"]               = "Tab",
        ["Clear"]             = "Clear",
        ["Return"]            = "Return",
        ["Pause"]             = "Pause",
        ["Escape"]            = "Escape",
        ["Space"]             = "Space",
        ["QuotedDouble"]      = '"',
        ["Hash"]              = "#",
        ["Dollar"]            = "$",
        ["Percent"]           = "%",
        ["Ampersand"]         = "&",
        ["Quote"]             = "'",
        ["LeftParenthesis"]   = "(",
        ["RightParenthesis"]  = " )",
        ["Asterisk"]          = "*",
        ["Plus"]              = "+",
        ["Comma"]             = ",",
        ["Minus"]             = "-",
        ["Period"]            = ".",
        ["Slash"]             = "`",
        ["Three"]             = "3",
        ["Seven"]             = "7",
        ["Eight"]             = "8",
        ["Colon"]             = ":",
        ["Semicolon"]         = ";",
        ["LessThan"]          = "<",
        ["GreaterThan"]       = ">",
        ["Question"]          = "?",
        ["Equals"]            = "=",
        ["At"]                = "@",
        ["LeftBracket"]       = "LeftBracket",
        ["RightBracket"]      = "RightBracked",
        ["BackSlash"]         = "BackSlash",
        ["Caret"]             = "^",
        ["Underscore"]        = "_",
        ["Backquote"]         = "`",
        ["LeftCurly"]         = "{",
        ["Pipe"]              = "|",
        ["RightCurly"]        = "}",
        ["Tilde"]             = "~",
        ["Delete"]            = "Delete",
        ["End"]               = "End",
        ["KeypadZero"]        = "Keypad0",
        ["KeypadOne"]         = "Keypad1",
        ["KeypadTwo"]         = "Keypad2",
        ["KeypadThree"]       = "Keypad3",
        ["KeypadFour"]        = "Keypad4",
        ["KeypadFive"]        = "Keypad5",
        ["KeypadSix"]         = "Keypad6",
        ["KeypadSeven"]       = "Keypad7",
        ["KeypadEight"]       = "Keypad8",
        ["KeypadNine"]        = "Keypad9",
        ["KeypadPeriod"]      = "KeypadP",
        ["KeypadDivide"]      = "KeypadD",
        ["KeypadMultiply"]    = "KeypadM",
        ["KeypadMinus"]       = "KeypadM",
        ["KeypadPlus"]        = "KeypadP",
        ["KeypadEnter"]       = "KeypadE",
        ["KeypadEquals"]      = "KeypadE",
        ["Insert"]            = "Insert",
        ["Home"]              = "Home",
        ["PageUp"]            = "PageUp",
        ["PageDown"]          = "PageDown",
        ["RightShift"]        = "RightShift",
        ["LeftShift"]         = "LeftShift",
        ["RightControl"]      = "RightControl",
        ["LeftControl"]       = "LeftControl",
        ["LeftAlt"]           = "LeftAlt",
        ["RightAlt"]          = "RightAlt"
    }

    -- Folders
    if not isfolder(Library.Directory) then 
        makefolder(Library.Directory)
    end

    for _, Folder in Library.Folders do 
        if not isfolder(Library.Directory .. Folder) then 
            makefolder(Library.Directory .. Folder)
        end
    end



    local Themes = {
        ["Preset"] = {
            ["Border"] = Color3.fromRGB(2, 0, 0),
            ["Outline"] = Color3.fromRGB(46, 16, 19),
            ["Background"] = Color3.fromRGB(11, 7, 8),
            ["Inline"] = Color3.fromRGB(18, 11, 12),
            ["Accent"] = Color3.fromRGB(225, 29, 46),
            ["Text"] = Color3.fromRGB(236, 226, 227),
            ["Inactive Text"] = Color3.fromRGB(138, 112, 115),
            ["Element"] = Color3.fromRGB(34, 19, 21),
            ["Element 2"] = Color3.fromRGB(56, 26, 30),
            ["Hovered Element"] = Color3.fromRGB(68, 30, 35)
        }
    }

    Library.Theme = Themes.Preset

    -- Custom Font
    local CustomFont = { } do
        function CustomFont:New(Name, Weight, Style, Data)
            if not isfile(Data.Id) then 
                writefile(Data.Id, game:HttpGet(Data.Url))
            end

            local Data = {
                name = Name,
                faces = {
                    {
                        name = Name,
                        weight = Weight,
                        style = Style,
                        assetId = getcustomasset(Data.Id)
                    }
                }
            }

            writefile(`{Library.Directory .. Library.Folders.Assets}/{Name}.font`, HttpService:JSONEncode(Data))
            return Font.new(getcustomasset(`{Library.Directory .. Library.Folders.Assets}/{Name}.font`))
        end

        local ok, font = pcall(function()
            return CustomFont:New("TahomaXP", 400, "Regular", {
                Id = Library.Directory .. Library.Folders.Assets .. "/TahomaXP.ttf",
                Url = "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/windows-xp-tahoma.ttf"
            })
        end)
        Library.Font = ok and font or Font.fromEnum(Enum.Font.Arial)
    end

    -- icons: the same lucide icon pack Obsidian uses
    do
        local okIcons, Icons = pcall(function()
            return loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua"))()
        end)
        Library.GetIcon = function(Self, Name)
            if not okIcons or type(Icons) ~= "table" or type(Name) ~= "string" then return nil end
            local ok, Icon = pcall(Icons.GetAsset, Name)
            if ok and type(Icon) == "table" and (Icon.Url or Icon.Id or Icon.Image) then return Icon end
            return nil
        end
    end

    Library.Exit = function(Self)
        for _, Connection in Library.Connections do 
            Connection:Disconnect()
        end

        for _, Thread in Library.Threads do 
            coroutine.close(Thread)
        end

        if Self.Holder then 
            Self.Holder.Instance:Destroy()
        end

        if Self.UnusedHolder then 
            Self.UnusedHolder.Instance:Destroy()
        end

        for Index, Value in Library.Notifications do 
            Value.Items.Notification.Instance:Destroy()
        end

        if Self.NotifHolder then 
            Self.NotifHolder.Instance:Destroy()
        end

        Library = nil
        getgenv().Library = nil
    end

    Library.Create = function(Self, Class, Properties)
        local Data = {
            Class = Class,
            Properties = Properties,
            Instance = Instance.new(Class)
        }

        for Index, Property in Properties do 
            if Property == "FontFace" then
                Data.Instance[Property] = Library.Font
                continue
            end

            if Property == "TextSize" then 
                Data.Instance[Property] = Library.FontSize
                continue
            end

            if Property == "Name" then 
                Data.Instance[Property] = "\0"
                continue
            end

            if Class == "TextButton" then 
                if Property == "AutoButtonColor" then 
                    Data.Instance[Property] = false
                    continue
                end

                if Property == "Text" then 
                    Data.Instance[Property] = ""
                    continue
                end
            end

            Data.Instance[Index] = Property
        end

        return setmetatable(Data, Library)
    end

    Library.Thread = function(Self, Function)
        local NewThread = coroutine.create(Function)
        
        coroutine.wrap(function()
            coroutine.resume(NewThread)
        end)()

        table.insert(Library.Threads, NewThread)
        return NewThread
    end

    Library.Connect = function(Self, Signal, Callback)
        local Connection

        if Self.Instance then
            if Self.Instance[Signal] then 
                if IsMobile and Signal == "MouseButton1Down" then 
                    local StartPos = nil
                    local C1 = Self.Instance.InputBegan:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1 then
                            StartPos = Input.Position
                        end
                    end)
                    local C2 = Self.Instance.InputEnded:Connect(function(Input)
                        if (Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1) and StartPos then
                            local Moved = (Input.Position - StartPos).Magnitude
                            StartPos = nil
                            if Moved <= 12 then
                                Callback(Input)
                            end
                        end
                    end)
                    table.insert(Library.Connections, C1)
                    table.insert(Library.Connections, C2)
                    return C1
                end
                
                Connection = Self.Instance[Signal]:Connect(Callback)
            else
                Connection = Signal:Connect(Callback)
            end
        else
            Connection = Signal:Connect(Callback)
        end

        table.insert(Library.Connections, Connection)
        return Connection
    end

    Library.Tween = function(Self, Properties, Info, IsRawItem)
        if not Library then return end 

        local Object = Self.Instance or IsRawItem
        Info = Info or TweenInfo.new(Library.Animation.Time, Enum.EasingStyle[Library.Animation.Style], Enum.EasingDirection[Library.Animation.Direction])

        if not Object then 
            return 
        end

        local NewTween = TweenService:Create(Object, Info, Properties)
        NewTween:Play()

        return NewTween
    end

    Library.GetTweenProperty = function(Self, IsRawItem)
        local Object = Self.Instance or IsRawItem

        if not Object then 
            return { }
        end

        if Object:IsA("Frame") then
            return { "BackgroundTransparency" }
        elseif Object:IsA("TextLabel") or Object:IsA("TextButton") then
            return { "TextTransparency", "BackgroundTransparency" }
        elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
            return { "BackgroundTransparency", "ImageTransparency" }
        elseif Object:IsA("ScrollingFrame") then
            return { "BackgroundTransparency", "ScrollBarImageTransparency" }
        elseif Object:IsA("TextBox") then
            return { "TextTransparency", "BackgroundTransparency" }
        elseif Object:IsA("UIStroke") then 
            return { "Transparency" }
        end
    end

    Library.Fade = function(Self, Property, Visibility, IsRawItem)
        local Object = Self.Instance or IsRawItem

        if not Object then 
            return 
        end

        local OldTransparency = Object[Property]
        Object[Property] = Visibility and 1 or OldTransparency

        local NewTween = Library:Tween({[Property] = Visibility and OldTransparency or 1}, nil, Object)

        Library:Connect(NewTween.Completed, function()
            if not Visibility then 
                task.wait()
                Object[Property] = OldTransparency
            end
        end)

        return NewTween
    end

    Library.FadeDescendants = function(Self, Visibility, Callback)
        if Visibility then 
            Self.Instance.Visible = true 
        end

        local NewTween 

        local Children = Self.Instance:GetDescendants()
        table.insert(Children, Self.Instance)

        for _, Child in Children do 
            local TransparencyProperty = Library:GetTweenProperty(Child)

            if not TransparencyProperty then 
                continue 
            end

            if type(TransparencyProperty) == "table" then
                for _, Property in TransparencyProperty do
                    NewTween = Library:Fade(Property, Visibility, Child)
                end
            else
                NewTween = Library:Fade(TransparencyProperty, Visibility, Child)
            end
        end

        Library:Connect(NewTween.Completed, function()
            if Callback and type(Callback) == "function" then 
                Callback()
            end

            Self.Instance.Visible = Visibility
        end)
    end

    Library.MakeDraggable = function(Self)
        if not Self.Instance then 
            return
        end
    
        local Gui = Self.Instance
        local Dragging = false 
        local DragStart
        local StartPosition 
        Self.__CanLock = true
    
        local Set = function(Input)
            local Scale = Library:GetScreenScale()
            local DragDelta = (Input.Position - DragStart) / Scale
            
            local NewX = StartPosition.X.Offset + DragDelta.X
            local NewY = StartPosition.Y.Offset + DragDelta.Y

            local ScreenSize = Gui.Parent.AbsoluteSize / Scale
            local GuiSize = Gui.AbsoluteSize / Scale
            
            NewX = math.clamp(NewX, 0, ScreenSize.X - GuiSize.X)
            NewY = math.clamp(NewY, 0, ScreenSize.Y - GuiSize.Y)
    
            Self:Tween({Position = UDim2.new(0, NewX, 0, NewY)}, TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
        end
    
        local InputChanged
    
        Self:Connect("InputBegan", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Library.DragLocked then return end
                Dragging = true
                DragStart = Input.Position
                StartPosition = Gui.Position
    
                if InputChanged then 
                    return
                end
    
                InputChanged = Input.Changed:Connect(function()
                    if Input.UserInputState == Enum.UserInputState.End then
                        Dragging = false
                        InputChanged:Disconnect()
                        InputChanged = nil
                    end
                end)
            end
        end)
    
        Library:Connect(UserInputService.InputChanged, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                if Dragging then
                    Set(Input)
                end
            end
        end)
    
        return Dragging
    end

    Library.MakeResizeable = function(Self, Minimum)
        if not Self.Instance then 
            return
        end

        local Gui = Self.Instance

        local Resizing = false 
        local CurrentSide = nil

        local StartMouse = nil 
        local StartPosition = nil 
        local StartSize = nil
        
        local EdgeThickness = 2

        local MakeEdge = function(Name, Position, Size)
            local Button = Library:Create("TextButton", {
                Name = "\0",
                Size = Size,
                Position = Position,
                BackgroundColor3 = Color3.fromRGB(166, 147, 243),
                BackgroundTransparency = 1,
                Text = "",
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Parent = Gui,
            })  Button:AddToTheme({BackgroundColor3 = "Accent"})

            return Button
        end

        local Edges = {
            {Button = MakeEdge(
                "Left", 
                UDim2.new(0, 0, 0, 0), 
                UDim2.new(0, EdgeThickness, 1, 0)), 
                Side = "L"
            },

            {Button = MakeEdge(
                "Right", 
                UDim2.new(1, -EdgeThickness, 0, 0), 
                UDim2.new(0, EdgeThickness, 1, 0)), 
                Side = "R"
            },

            {Button = MakeEdge(
                "Top", UDim2.new(0, 0, 0, 0), 
                UDim2.new(1, 0, 0, EdgeThickness)), 
                Side = "T"
            },

            {Button = MakeEdge(
                "Bottom", 
                UDim2.new(0, 0, 1, -EdgeThickness), 
                UDim2.new(1, 0, 0, EdgeThickness)), 
                Side = "B"
            },
        }

        local BeginResizing = function(Side)
            Resizing = true 
            CurrentSide = Side 

            StartMouse = UserInputService:GetMouseLocation()

            StartPosition = Vector2.new(Gui.Position.X.Offset, Gui.Position.Y.Offset)
            StartSize = Vector2.new(Gui.Size.X.Offset, Gui.Size.Y.Offset)
            
            for Index, Value in Edges do 
                Value.Button.Instance.BackgroundTransparency = (Value.Side == Side) and 0 or 1
            end
        end

        local EndResizing = function()
            Resizing = false 
            CurrentSide = nil

            for Index, Value in Edges do 
                Value.Button.Instance.BackgroundTransparency = 1
            end
        end

        for Index, Value in Edges do 
            Value.Button:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    BeginResizing(Value.Side)
                end
            end)
        end

        Library:Connect(UserInputService.InputEnded, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Resizing then
                    EndResizing()
                end
            end
        end)

        Library:Connect(RunService.RenderStepped, function()
            if not Resizing or not CurrentSide then 
                return 
            end

            local MouseLocation = UserInputService:GetMouseLocation()
            local dx = MouseLocation.X - StartMouse.X
            local dy = MouseLocation.Y - StartMouse.Y
        
            local x, y = StartPosition.X, StartPosition.Y
            local w, h = StartSize.X, StartSize.Y

            if CurrentSide == "L" then
                x = StartPosition.X + dx
                w = StartSize.X - dx
            elseif CurrentSide == "R" then
                w = StartSize.X + dx
            elseif CurrentSide == "T" then
                y = StartPosition.Y + dy
                h = StartSize.Y - dy
            elseif CurrentSide == "B" then
                h = StartSize.Y + dy
            end
        
            if w < Minimum.X then
                if CurrentSide == "L" then
                    x = x - (Minimum.X - w)
                end
                w = Minimum.X
            end
            if h < Minimum.Y then
                if CurrentSide == "T" then
                    y = y - (Minimum.Y - h)
                end
                h = Minimum.Y
            end
        
            Self:Tween({Position = UDim2.fromOffset(x, y)}, TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
            Self:Tween({Size = UDim2.fromOffset(w, h)}, TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
        end)
    end

    Library.IsMouseOverFrame = function(Self)
        if not Self.Instance then 
            return 
        end

        local Object = Self.Instance

        local MousePosition = Vector2.new(Mouse.X, Mouse.Y)

        return MousePosition.X >= Object.AbsolutePosition.X and MousePosition.X <= Object.AbsolutePosition.X + Object.AbsoluteSize.X 
        and MousePosition.Y >= Object.AbsolutePosition.Y and MousePosition.Y <= Object.AbsolutePosition.Y + Object.AbsoluteSize.Y
    end

    Library.SafeCall = function(Self, Function, ...)
        local Arguements = { ... }
        local Success, Result = pcall(Function, table.unpack(Arguements))

        if not Success then
            warn(Result)
            return false
        end

        return Success, Result
    end

    Library.Round = function(Self, Number, Float)
        local Multiplier = 1 / (Float or 1)
        return math.floor(Number * Multiplier) / Multiplier
    end

    Library.GetConfig = function(Self)
        local Config = { }

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do 
                if type(Value) == "table" and Value.Key then
                    Config[Index] = {Key = tostring(Value.Key), Mode = Value.Mode}
                elseif type(Value) == "table" and Value.Color then
                    Config[Index] = {Color = "#" .. Value.HexValue, Alpha = Value.Alpha}
                else
                    Config[Index] = Value
                end
            end
        end)

        if not Success then
            warn("Failed to get config:\n"..Result)
            return
        end

        return HttpService:JSONEncode(Config)
    end

    Library.LoadConfig = function(Self, Config)
        local Decoded = HttpService:JSONDecode(Config)

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do 
                local SetFunction = Library.SetFlags[Index]

                if not SetFunction then
                    continue
                end

                if type(Value) == "table" and Value.Key then 
                    SetFunction(Value)
                elseif type(Value) == "table" and Value.Color then
                    SetFunction(Value.Color, Value.Alpha)
                else
                    SetFunction(Value)
                end
            end
        end)

        return Success, Result
    end

    Library.GetConfigsList = function(Self, Element)
        local List = { }
        local ReturnList = { }

        List = listfiles(Library.Directory .. Library.Folders.Configs)

        for Index = 1, #List do 
            local File = List[Index]

            if File:sub(-5) == ".json" then
                local Position = File:find(".json", 1, true)
                local StartPosition = Position

                local Character = File:sub(Position, Position)
                while Character ~= "/" and Character ~= "\\" and Character ~= "" do
                    Position = Position - 1
                    Character = File:sub(Position, Position)
                end

                if Character == "/" or Character == "\\" then
                    table.insert(ReturnList, File:sub(Position + 1, StartPosition - 1))
                end
            end
        end

        Element:Refresh(ReturnList)
    end

    Library.AddToTheme = function(Self, Properties)
        local Object = Self.Instance

        local ThemeData = {
            Item = Object,
            Properties = Properties,
        }

        for Property, Value in ThemeData.Properties do
            if type(Value) == "string" then
                if not Library.Theme[Value] then
                    Object[Property] = Value 
                end

                Object[Property] = Library.Theme[Value]
            else
                Object[Property] = Value()
            end
        end

        table.insert(Library.ThemingStuff, ThemeData)
        Library.ThemeMap[Object] = ThemeData
        return Self
    end

    Library.ChangeItemTheme = function(Self, Properties)
        local Object = Self.Instance

        if not Library.ThemeMap[Object] then 
            return
        end

        Library.ThemeMap[Object].Properties = Properties
        Library.ThemeMap[Object] = Library.ThemeMap[Object]
    end

    Library.ChangeTheme = function(Self, Theme, Color)
        Library.Theme[Theme] = Color

        for _, Item in Library.ThemingStuff do
            for Property, Value in Item.Properties do
                if type(Value) == "string" and Value == Theme then
                    Item.Item[Property] = Color
                elseif type(Value) == "function" then
                    Item.Item[Property] = Value()
                end
            end
        end
    end

    Library.OnHover = function(Self, OnHoverEnter, OnHoverLeave)
        local Object = Self.Instance

        if not Object then 
            return 
        end 

        Library:Connect(Object.MouseEnter, OnHoverEnter)
        Library:Connect(Object.MouseLeave, OnHoverLeave)
    end

    Library.GetScreenScale = function(Self)
        local Scale = 1
    
        for _, Obj in Library.Holder.Instance:GetDescendants() do
            if Obj:IsA("UIScale") then
                Scale *= Obj.Scale
            end
        end
    
        return Scale
    end
    
    Library.PopupPosition = function(Self, Anchor, Popup, ExtraY)
        local Scale = Library:GetScreenScale()
        ExtraY = ExtraY or 0
    
        local X = Anchor.AbsolutePosition.X / Scale
        local Y = (Anchor.AbsolutePosition.Y + Anchor.AbsoluteSize.Y + GuiInset + ExtraY) / Scale
    
        return UDim2.fromOffset(X, Y)
    end

    Library.VisibleCheck = function(Self)
        local Object = Self.Instance 

        if not Object then 
            return 
        end

        local OriginalParent = Object.Parent

        Library:Connect(Object:GetPropertyChangedSignal("Visible"), function()
            local IsVisible = Object.Visible
            Object.Parent = IsVisible and OriginalParent or Library.UnusedHolder.Instance
        end)
    end

    Library.GetTheme = function(Self)
        local Config = { }

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do 
                if type(Value) == "table" and Value.Color and Value.Flag:find("Theming") then
                    Config[Index] = {Color = "#" .. Value.HexValue, Alpha = Value.Alpha}
                end
            end
        end)

        if not Success then
            warn("Failed to get theme:\n"..Result)
            return
        end

        return HttpService:JSONEncode(Config)
    end

    Library.LoadTheme = function(Self, Config)
        local Decoded = HttpService:JSONDecode(Config)

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do 
                local SetFunction = Library.SetFlags[Index]

                if not SetFunction then
                    continue
                end

                if type(Value) == "table" and Value.Color then
                    SetFunction(Value.Color, Value.Alpha)
                end
            end
        end)

        return Success, Result
    end

    Library.GetThemesList = function(Self, Element)
        local List = { }
        local ReturnList = { }

        List = listfiles(Library.Directory .. Library.Folders.Themes)

        for Index = 1, #List do 
            local File = List[Index]

            if File:sub(-5) == ".json" then
                local Position = File:find(".json", 1, true)
                local StartPosition = Position

                local Character = File:sub(Position, Position)
                while Character ~= "/" and Character ~= "\\" and Character ~= "" do
                    Position = Position - 1
                    Character = File:sub(Position, Position)
                end

                if Character == "/" or Character == "\\" then
                    table.insert(ReturnList, File:sub(Position + 1, StartPosition - 1))
                end
            end
        end

        Element:Refresh(ReturnList)
    end

    Library.Holder = Library:Create("ScreenGui", {
        Parent = gethui(),
        IgnoreGuiInset = true,
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        ResetOnSpawn = false
    })

    Library.NotifHolder = Library:Create("ScreenGui", {
        Parent = gethui(),
        IgnoreGuiInset = true,
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        ResetOnSpawn = false
    })

    Library.UnusedHolder = Library:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        Enabled = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        ResetOnSpawn = false
    })

    -- themes
    Library:Thread(function()
        writefile(Library.Directory .. Library.Folders.Themes .. "/ZRHUB Red.json", '{"AccentTheming":{"Color":"#e11d2e","Alpha":0},"BackgroundTheming":{"Color":"#0b0708","Alpha":0},"Hovered ElementTheming":{"Color":"#441e23","Alpha":0},"OutlineTheming":{"Color":"#2e1013","Alpha":0},"InlineTheming":{"Color":"#120b0c","Alpha":0},"ElementTheming":{"Color":"#221315","Alpha":0},"Element 2Theming":{"Color":"#381a1e","Alpha":0},"BorderTheming":{"Color":"#020000","Alpha":0},"Inactive TextTheming":{"Color":"#8a7073","Alpha":0},"TextTheming":{"Color":"#ece2e3","Alpha":0}}')
        writefile(Library.Directory .. Library.Folders.Themes .. "/Sky.json", '{"MenuKeybindModeDropdown":"Toggle","AccentTheming":{"Color":"#93eeff","Alpha":0},"BackgroundTheming":{"Color":"#141718","Alpha":0},"color":{"Color":"#ffffff","Alpha":0},"MenuKeybind":{"Key":"Enum.KeyCode.X","Mode":"Toggle"},"keybindModeDropdown":"Toggle","keybind2ModeDropdown":"Toggle","Hovered ElementTheming":{"Color":"#444949","Alpha":0},"keybind2ShowInKeybindsList":true,"target":"Head","OutlineTheming":{"Color":"#292d2e","Alpha":0},"keybind3ShowInKeybindsList":true,"InlineTheming":{"Color":"#1f2324","Alpha":0},"keybind":{"Key":"Enum.KeyCode.E","Mode":"Toggle"},"keybind3":{"Key":"Enum.KeyCode.R","Mode":"Toggle"},"keybind3ModeDropdown":"Toggle","ElementTheming":{"Color":"#2e3131","Alpha":0},"Element 2Theming":{"Color":"#454a4b","Alpha":0},"keybind2":{"Key":"Enum.KeyCode.F","Mode":"Toggle"},"ThemeName":"Sky","BorderTheming":{"Color":"#1a1d1d","Alpha":0},"AutoParry":false,"ConfigName":"","keybindShowInKeybindsList":true,"Inactive TextTheming":{"Color":"#868686","Alpha":0},"walkspeed":16,"TextTheming":{"Color":"#ffffff","Alpha":0},"MenuKeybindShowInKeybindsList":true,"textbox":"default"}')
        writefile(Library.Directory .. Library.Folders.Themes .. "/Magma.json", '{"MenuKeybindModeDropdown":"Toggle","AccentTheming":{"Color":"#e92b1a","Alpha":0},"BackgroundTheming":{"Color":"#221c1c","Alpha":0},"color":{"Color":"#ffffff","Alpha":0},"MenuKeybind":{"Key":"Enum.KeyCode.X","Mode":"Toggle"},"keybindModeDropdown":"Toggle","keybind2ModeDropdown":"Toggle","Hovered ElementTheming":{"Color":"#362a2a","Alpha":0},"keybind2ShowInKeybindsList":true,"target":"Head","OutlineTheming":{"Color":"#291d1d","Alpha":0},"keybind3ShowInKeybindsList":true,"InlineTheming":{"Color":"#1f1717","Alpha":0},"keybind":{"Key":"Enum.KeyCode.E","Mode":"Toggle"},"keybind3":{"Key":"Enum.KeyCode.R","Mode":"Toggle"},"keybind3ModeDropdown":"Toggle","ElementTheming":{"Color":"#292121","Alpha":0},"Element 2Theming":{"Color":"#363131","Alpha":0},"keybind2":{"Key":"Enum.KeyCode.F","Mode":"Toggle"},"ThemeName":"Magma","BorderTheming":{"Color":"#000000","Alpha":0},"AutoParry":true,"ConfigName":"","keybindShowInKeybindsList":true,"Inactive TextTheming":{"Color":"#867979","Alpha":0},"walkspeed":16,"TextTheming":{"Color":"#d0cfe3","Alpha":0},"MenuKeybindShowInKeybindsList":true,"textbox":"default"}')
        writefile(Library.Directory .. Library.Folders.Themes .. "/Sand.json", '{"MenuKeybindModeDropdown":"Toggle","AccentTheming":{"Color":"#ffe593","Alpha":0},"BackgroundTheming":{"Color":"#2d2e25","Alpha":0},"color":{"Color":"#ffffff","Alpha":0},"MenuKeybind":{"Key":"Enum.KeyCode.X","Mode":"Toggle"},"keybindModeDropdown":"Toggle","keybind2ModeDropdown":"Toggle","Hovered ElementTheming":{"Color":"#47473b","Alpha":0},"keybind2ShowInKeybindsList":true,"target":"Head","OutlineTheming":{"Color":"#585344","Alpha":0},"keybind3ShowInKeybindsList":true,"InlineTheming":{"Color":"#3f4137","Alpha":0},"keybind":{"Key":"Enum.KeyCode.E","Mode":"Toggle"},"keybind3":{"Key":"Enum.KeyCode.R","Mode":"Toggle"},"keybind3ModeDropdown":"Toggle","ElementTheming":{"Color":"#36362c","Alpha":0},"Element 2Theming":{"Color":"#414133","Alpha":0},"keybind2":{"Key":"Enum.KeyCode.F","Mode":"Toggle"},"ThemeName":"Sand","BorderTheming":{"Color":"#141403","Alpha":0},"AutoParry":false,"ConfigName":"","keybindShowInKeybindsList":true,"Inactive TextTheming":{"Color":"#888784","Alpha":0},"walkspeed":16,"TextTheming":{"Color":"#d0cfe3","Alpha":0},"MenuKeybindShowInKeybindsList":true,"textbox":"default"}')
        writefile(Library.Directory .. Library.Folders.Themes .. "/Navy.json", '{"MenuKeybindModeDropdown":"Toggle","AccentTheming":{"Color":"#0066ff","Alpha":0},"BackgroundTheming":{"Color":"#1c1e24","Alpha":0},"color":{"Color":"#ffffff","Alpha":0},"Watermark":true,"keybind2ModeDropdown":"Toggle","keybindModeDropdown":"Toggle","Hovered ElementTheming":{"Color":"#282b31","Alpha":0},"keybind2ShowInKeybindsList":true,"ThemeName":"Navy","InlineTheming":{"Color":"#202229","Alpha":0},"textbox":"default","OutlineTheming":{"Color":"#252a36","Alpha":0},"keybind":{"Key":"Enum.KeyCode.E","Mode":"Toggle"},"MenuKeybind":{"Key":"Enum.KeyCode.X","Mode":"Toggle"},"BorderTheming":{"Color":"#030303","Alpha":0},"keybind3":{"Key":"Enum.KeyCode.R","Mode":"Toggle"},"keybind3ModeDropdown":"Toggle","ElementTheming":{"Color":"#1d202b","Alpha":0},"Keybind list":true,"keybind2":{"Key":"Enum.KeyCode.F","Mode":"Toggle"},"AutoParry":true,"keybind3ShowInKeybindsList":true,"Element 2Theming":{"Color":"#3e414b","Alpha":0},"keybindShowInKeybindsList":true,"ConfigName":"","Inactive TextTheming":{"Color":"#65697e","Alpha":0},"walkspeed":34,"TextTheming":{"Color":"#a5a4bb","Alpha":0},"MenuKeybindShowInKeybindsList":true,"target":"Head"}')
    end)

    do
        local ColorpickerInfo = TweenInfo.new(Library.ColorpickerAnimation.Time, Enum.EasingStyle[Library.ColorpickerAnimation.Style], Enum.EasingDirection[Library.ColorpickerAnimation.Direction])

        Library.CreateColorpicker = function(Self, Data)
            local Colorpicker = {
                Hue = 0,
                Saturation = 0,
                Value = 0,

                Alpha = 0,

                Color = Color3.fromRGB(255, 255, 255),
                HexValue = "#FFFFFF",

                Flag = Data.Flag,
                IsOpen = false,

                Items = { }
            }

            local Items = { } do 
                Items["ColorpickerButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Data.Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 23, 0, 9),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 57, 83)
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["ColorpickerButton"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })                

                Items["ColorpickerWindow"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.Holder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1049, 0, 216),
                    Size = UDim2.new(0, 240, 0, 190),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Items["CurrentColor"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 10, 1, -10),
                    Size = UDim2.new(1, -20, 0, 10),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 57, 83)
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["CurrentColor"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CurrentColor"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CurrentColor"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Items["Alpha"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -10, 0, 10),
                    Size = UDim2.new(0, 15, 1, -40),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 57, 83)
                })
                
                Items["Fill"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Fill"].Instance,
                    Rotation = -90,
                    Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1)
                }
                })
                
                Items["AlphaDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["AlphaDragger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Items["Hue"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -35, 0, 10),
                    Size = UDim2.new(0, 15, 1, -40),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
                }
                })
                
                Items["HueDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["HueDragger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Items["Palette"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 10, 0, 10),
                    Size = UDim2.new(1, -70, 1, -40),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 57, 83)
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Items["Saturation"] = Library:Create("Frame", {
                    Name = "\0",
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(1, 1, 1, 0),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Saturation"].Instance,
                    Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0)
                }
                })
                
                Items["Value"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(1, 1, 1, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Value"].Instance,
                    Rotation = 90,
                    Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0)
                }
                })
                
                Items["PaletteDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(0, 1, 0, 1),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["PaletteDragger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({Color = 'Border'})                

                Colorpicker.Items = Items
            end

            function Colorpicker:SetVisibility(Bool)
                Items["ColorpickerButton"].Instance.Visible = Bool
            end

            function Colorpicker:Update(IsFromAlpha)
                local Hue, Saturation, Value = Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value
                Colorpicker.Color = Color3.fromHSV(Hue, Saturation, Value)
                Colorpicker.HexValue = Colorpicker.Color:ToHex()
        
                Items["ColorpickerButton"]:Tween({BackgroundColor3 = Colorpicker.Color})
                Items["Palette"]:Tween({BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)})

                Flags[Colorpicker.Flag] = {
                    Alpha = Colorpicker.Alpha,
                    Color = Colorpicker.Color,
                    HexValue = Colorpicker.HexValue,
                    Flag = Colorpicker.Flag,
                    Transparency = 1 - Colorpicker.Alpha
                }

                Items["CurrentColor"]:Tween({BackgroundColor3 = Colorpicker.Color})
    
                if not IsFromAlpha then 
                    Items["Alpha"]:Tween({BackgroundColor3 = Colorpicker.Color})
                end
    
                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Colorpicker.Color, Colorpicker.Alpha)
                end
            end

            local Debounce = false 
            local ColorpickerWindow = Items["ColorpickerWindow"].Instance
            local ColorpickerButton = Items["ColorpickerButton"].Instance

            local IsSettings = Data.Section and Data.Section.IsSettings

            function Colorpicker:SetOpen(Bool)
                if Debounce then 
                    return 
                end

                Colorpicker.IsOpen = Bool

                Debounce = true 
                
                if Colorpicker.IsOpen then 
                    ColorpickerWindow.Position = Library:PopupPosition(ColorpickerButton, ColorpickerWindow, 0)

                    ColorpickerWindow.Visible = true
                    Items["ColorpickerWindow"]:Tween({
                        Position = Library:PopupPosition(ColorpickerButton, ColorpickerWindow, 10)
                    })

                    Items["ColorpickerWindow"]:FadeDescendants(true, function()
                        Debounce = false
                    end)

                    for Index, Value in Library.OpenFrames do
                        if Value ~= IsSettings then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Colorpicker] = Colorpicker 
                else
                    Items["ColorpickerWindow"]:Tween({
                        Position = Library:PopupPosition(ColorpickerButton, ColorpickerWindow, -10)
                    })

                    Items["ColorpickerWindow"]:FadeDescendants(false, function()
                        Debounce = false
                    end)

                    if Library.OpenFrames[Colorpicker] then 
                        Library.OpenFrames[Colorpicker] = nil
                    end
                end

                local Descendants = ColorpickerWindow:GetDescendants()
                table.insert(Descendants, ColorpickerWindow)

                for Index, Value in Descendants do 
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if IsSettings then
                        Value.ZIndex = Colorpicker.IsOpen and Library.ZIndexOrder.ColorpickerWindow + 4 or 1
                    else 
                        Value.ZIndex = Colorpicker.IsOpen and Library.ZIndexOrder.ColorpickerWindow or 1
                    end
                end
            end

            Items["ColorpickerWindow"]:VisibleCheck()
    
            local SlidingPalette = false
            local PaletteChanged
            
            function Colorpicker:SlidePalette(Input)
                if not Input or not SlidingPalette then
                    return
                end
    
                local ValueX = math.clamp(1 - (Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local ValueY = math.clamp(1 - (Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)
    
                Colorpicker.Saturation = ValueX
                Colorpicker.Value = ValueY
    
                local SlideX = math.clamp((Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local SlideY = math.clamp((Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)
    
                Items["PaletteDragger"]:Tween({Position = UDim2.new(SlideX, 0, SlideY, 0)}, ColorpickerInfo)
                Colorpicker:Update()
            end
            
            local SlidingHue = false
            local HueChanged
    
            function Colorpicker:SlideHue(Input)
                if not Input or not SlidingHue then
                    return
                end

                local ValueY = math.clamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 1)
    
                Colorpicker.Hue = ValueY
    
                local SlideY = math.clamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 0.99)
    
                Items["HueDragger"]:Tween({Position = UDim2.new(0, 0, SlideY, 0)}, ColorpickerInfo)
                Colorpicker:Update()
            end
    
            local SlidingAlpha = false 
            local AlphaChanged
    
            function Colorpicker:SlideAlpha(Input)
                if not Input or not SlidingAlpha then
                    return
                end
    
                local ValueY = math.clamp((Input.Position.Y - Items["Alpha"].Instance.AbsolutePosition.Y) / Items["Alpha"].Instance.AbsoluteSize.Y, 0, 1)
    
                Colorpicker.Alpha = ValueY
    
                local SlideY = math.clamp((Input.Position.Y - Items["Alpha"].Instance.AbsolutePosition.Y) / Items["Alpha"].Instance.AbsoluteSize.Y, 0, 0.99)
    
                Items["AlphaDragger"]:Tween({Position = UDim2.new(0, 0, SlideY, 0)}, ColorpickerInfo)
                Colorpicker:Update(true)
            end
    
            function Colorpicker:Set(Color, Alpha)
                if type(Color) == "table" then
                    Color = Color3.fromRGB(Color[1], Color[2], Color[3])
                elseif type(Color) == "string" then
                    Color = Color3.fromHex(Color)
                else
                    Color = Color -- Shit
                end 

                Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value = Color:ToHSV()
                Colorpicker.Alpha = Alpha or 0  
    
                local PaletteValueX = math.clamp(1 - Colorpicker.Saturation, 0, 0.99)
                local PaletteValueY = math.clamp(1 - Colorpicker.Value, 0, 0.99)
    
                local AlphaPositionY = math.clamp(Colorpicker.Alpha, 0, 0.99)
                    
                local HuePositionY = math.clamp(Colorpicker.Hue, 0, 0.99)
    
                Items["PaletteDragger"]:Tween({Position = UDim2.new(PaletteValueX, 0, PaletteValueY, 0)}, ColorpickerInfo)
                Items["HueDragger"]:Tween({Position = UDim2.new(0, 0, HuePositionY, 0)}, ColorpickerInfo)
                Items["AlphaDragger"]:Tween({Position = UDim2.new(0, 0, AlphaPositionY, 0)}, ColorpickerInfo)
                Colorpicker:Update()
            end

            Items["ColorpickerButton"]:Connect("MouseButton1Down", function()
                Colorpicker:SetOpen(not Colorpicker.IsOpen)
            end)
    
            Items["Palette"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingPalette = true 
    
                    Colorpicker:SlidePalette(Input)
    
                    if PaletteChanged then
                        return
                    end
    
                    PaletteChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingPalette = false
    
                            PaletteChanged:Disconnect()
                            PaletteChanged = nil
                        end
                    end)
                end
            end)
    
            Items["Hue"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingHue = true 
    
                    Colorpicker:SlideHue(Input)
    
                    if HueChanged then
                        return
                    end
    
                    HueChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingHue = false
    
                            HueChanged:Disconnect()
                            HueChanged = nil
                        end
                    end)
                end
            end)
    
            Items["Alpha"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingAlpha = true 
    
                    Colorpicker:SlideAlpha(Input)
    
                    if AlphaChanged then
                        return
                    end
    
                    AlphaChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingAlpha = false
    
                            AlphaChanged:Disconnect()
                            AlphaChanged = nil
                        end
                    end)
                end
            end)
    
            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if SlidingPalette then 
                        Colorpicker:SlidePalette(Input)
                    end
    
                    if SlidingHue then
                        Colorpicker:SlideHue(Input)
                    end
    
                    if SlidingAlpha then
                        Colorpicker:SlideAlpha(Input)
                    end
                end
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Colorpicker.IsOpen then
                        if Items["ColorpickerWindow"]:IsMouseOverFrame() then 
                            return 
                        end

                        Colorpicker:SetOpen(false)
                    end
                end
            end)

            if Data.Default then
                Colorpicker:Set(Data.Default, Data.Alpha)
            end
    
            SetFlags[Colorpicker.Flag] = function(Value, Alpha)
                Colorpicker:Set(Value, Alpha)
            end

            return Colorpicker, Items 
        end

        Library.CreateKeybind = function(Self, Data)
            local Keybind = {
                Flag = Data.Flag,
                IsOpen = false,

                Key = "",
                Mode = "",
                Value = "",

                Toggled = false,
                Picking = false,

                Items = { },
            }

            local Items = { } do
                Items["KeyButtonOutline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Data.Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 0, 0, 13),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["KeyButtonOutline"].Instance,
                    PaddingTop = UDim.new(0, 1),
                    PaddingBottom = UDim.new(0, 1),
                    PaddingRight = UDim.new(0, 1),
                    PaddingLeft = UDim.new(0, 1)
                })
                
                Items["KeyButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["KeyButtonOutline"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "none",
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Element 2"]
                }):AddToTheme({BackgroundColor3 = 'Element 2', TextColor3 = 'Text'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["KeyButton"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["KeyButton"].Instance,
                    PaddingBottom = UDim.new(0, 2),
                    PaddingRight = UDim.new(0, 5),
                    PaddingLeft = UDim.new(0, 6)
                })             
                
                Items["KeybindWindow"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.Holder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 200, 0, 50),
                    Position = UDim2.new(0.5749104022979736, 0, 0.8196721076965332, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    PaddingTop = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    Padding = UDim.new(0, 8)
                })                
                
                Keybind.Items = Items
            end

            Items["KeyButton"]:OnHover(function()
                Items["KeyButton"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["KeyButton"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            local Debounce = false
            local KeybindWindow = Items["KeybindWindow"].Instance
            local KeyButton = Items["KeyButton"].Instance

            local IsSettings = Data.Section and Data.Section.IsSettings

            function Keybind:SetOpen(Bool)
                if Debounce then 
                    return 
                end

                Keybind.IsOpen = Bool

                Debounce = true 
                
                if Keybind.IsOpen then 
                    KeybindWindow.Visible = true
                    KeybindWindow.Position = Library:PopupPosition(KeyButton, KeybindWindow, 0)

                    Items["KeybindWindow"]:Tween({
                        Position = Library:PopupPosition(KeyButton, KeybindWindow, 10)
                    })
                    
                    Items["KeybindWindow"]:FadeDescendants(true, function()
                        Debounce = false 
                    end)

                    for Index, Value in Library.OpenFrames do 
                        if Value ~= IsSettings then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Keybind] = Keybind 
                else
                    Items["KeybindWindow"]:Tween({
                        Position = Library:PopupPosition(KeyButton, KeybindWindow, -10)
                    })

                    Items["KeybindWindow"]:FadeDescendants(false, function()
                        Debounce = false
                    end)

                    if Library.OpenFrames[Keybind] then 
                        Library.OpenFrames[Keybind] = nil
                    end
                end

                local Descendants = KeybindWindow:GetDescendants()
                table.insert(Descendants, KeybindWindow)

                for Index, Value in Descendants do 
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if IsSettings then 
                        Value.ZIndex = Keybind.IsOpen and Library.ZIndexOrder.KeybindWindow or 1
                    else
                        Value.ZIndex = Keybind.IsOpen and Library.ZIndexOrder.KeybindWindow + 1 or 1
                    end
                end
            end

            Items["KeybindWindow"]:VisibleCheck()
    
            function Keybind:SetMode()
                Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }
    
                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end
            end

            local KeybindObject 

            if Library.KeyList and Data.Name ~= "Menu Keybind" then 
                KeybindObject = Library.KeyList:Add("", "", "")
            end

            local Update = function()
                if KeybindObject then 
                    KeybindObject:Set(Data.Name, Keybind.Mode, Keybind.Value)
                    KeybindObject:SetStatus(Keybind.Toggled)
                end
            end

            local ModeDropdown = Library:Dropdown({
                Name = "Mode",
                Flag = Keybind.Flag .. "ModeDropdown",
                Parent = Items["KeybindWindow"],
                Items = { "Toggle", "Hold", "Always" },
                Default = "Toggle",
                Callback = function(Value)
                    Keybind.Mode = Value
                    Keybind:SetMode()

                    if Value == "Always" then 
                        Keybind:Press(true)
                    end

                    Update()
                end
            })

            local ShowInKeybindsList = Library:Toggle({
                Name = "Show in keybinds list",
                Flag = Keybind.Flag .. "ShowInKeybindsList",
                Parent = Items["KeybindWindow"],
                Default = true,
                Callback = function(Value)
                    if KeybindObject then 
                        KeybindObject:SetVis(Value)
                        Update()
                    end
                end
            })
    
            function Keybind:Press(Bool)
                if Keybind.Mode == "Toggle" then 
                    Keybind.Toggled = not Keybind.Toggled
                elseif Keybind.Mode == "Hold" then 
                    Keybind.Toggled = Bool
                elseif Keybind.Mode == "Always" then 
                    Keybind.Toggled = true
                end
    
                Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }
    
                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end

                Update()
            end
    
            function Keybind:Set(Key) -- this is so shit but its whatever
                if string.find(tostring(Key), "Enum") then 
                    Keybind.Key = tostring(Key)
    
                    Key = Key.Name == "Backspace" and "none" or Key.Name
    
                    local KeyString = Keys[Keybind.Key] or string.gsub(Key, "Enum.", "") or "none"
                    local TextToDisplay = string.gsub(string.gsub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "none"
    
                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay:lower()
    
                    Flags[Keybind.Flag] = {
                        Mode = Keybind.Mode,
                        Key = Keybind.Key,
                        Toggled = Keybind.Toggled
                    }
    
                    if Data.Callback then 
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                elseif type(Key) == "table" then
                    local RealKey = Key.Key == "Backspace" and "none" or Key.Key
                    Keybind.Key = tostring(Key.Key)
    
                    if Key.Mode then
                        Keybind.Mode = Key.Mode
                        Keybind:SetMode()
                    else
                        Keybind.Mode = "Toggle"
                        Keybind:SetMode()
                    end
    
                    local KeyString = Keys[Keybind.Key] or string.gsub(tostring(RealKey), "Enum.", "") or RealKey
                    local TextToDisplay = KeyString and string.gsub(string.gsub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "none"
    
                    TextToDisplay = string.gsub(string.gsub(KeyString, "KeyCode.", ""), "UserInputType.", "")
    
                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay:lower()
    
                    if Data.Callback then 
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end
                    
                    Update()
                elseif table.find({"Toggle", "Hold", "Always"}, Key) then
                    Keybind.Mode = Key
                    Keybind:SetMode()
    
                    if Data.Callback then 
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                end

                Keybind.Picking = false
            end
    
            Items["KeyButton"]:Connect("MouseButton1Click", function()
                Keybind.Picking = true 
    
                Items["KeyButton"].Instance.Text = ". . ."
    
                local InputBegan
                InputBegan = UserInputService.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.Keyboard then 
                        Keybind:Set(Input.KeyCode)
                    else
                        Keybind:Set(Input.UserInputType)
                    end
    
                    InputBegan:Disconnect()
                    InputBegan = nil
                end)
            end)
    
            Library:Connect(UserInputService.InputBegan, function(Input, GPE)
                if Keybind.Value == "none" then
                    return
                end
    
                if not GPE then
                    if tostring(Input.KeyCode) == Keybind.Key then
                        if Keybind.Mode == "Toggle" then 
                            Keybind:Press()
                        elseif Keybind.Mode == "Hold" then 
                            Keybind:Press(true)
                        elseif Keybind.Mode == "Always" then 
                            Keybind:Press(true)
                        end
                    elseif tostring(Input.UserInputType) == Keybind.Key then
                        if Keybind.Mode == "Toggle" then 
                            Keybind:Press()
                        elseif Keybind.Mode == "Hold" then 
                            Keybind:Press(true)
                        elseif Keybind.Mode == "Always" then 
                            Keybind:Press(true)
                        end
                    end
                end

                if Input.UserInputType == Enum.UserInputType.MouseButton1 and Keybind.IsOpen then 
                    if not Items["KeybindWindow"]:IsMouseOverFrame() and not ModeDropdown.Items.OptionHolder:IsMouseOverFrame() then
                        Keybind:SetOpen(false)
                    end
                end
            end)
    
            Library:Connect(UserInputService.InputEnded, function(Input, GPE)
                if GPE then
                    return
                end

                if Keybind.Value == "None" then
                    return
                end
    
                if tostring(Input.KeyCode) == Keybind.Key then
                    if Keybind.Mode == "Hold" then 
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then 
                        Keybind:Press(true)
                    end
                elseif tostring(Input.UserInputType) == Keybind.Key then
                    if Keybind.Mode == "Hold" then 
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then 
                        Keybind:Press(true)
                    end
                end
            end)
    
            Items["KeyButton"]:Connect("MouseButton2Down", function()
                Keybind:SetOpen(not Keybind.IsOpen)
            end)
    
            if Data.Default then 
                Keybind:Set({
                    Mode = Data.Mode or "Toggle",
                    Key = Data.Default,
                })
            end
    
            SetFlags[Keybind.Flag] = function(Value)
                Keybind:Set(Value)
            end

            return Keybind, Items 
        end

        Library.Watermark = function(Self, Params)
            Params = Params or { }

            local Watermark = {
                Name = Params.Name or Params.name or "Watermark",

                Items = { }
            }

            local Items = { } do 
                Items["Watermark"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    AnchorPoint = Vector2.new(0, 0),
                    Position = UDim2.new(0, 10, 0, GuiInset + 10),
                    Size = UDim2.new(0, 0, 0, 53),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})

                Items["Watermark"]:MakeDraggable()
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    PaddingTop = UDim.new(0, 10),
                    PaddingBottom = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 10),
                    PaddingLeft = UDim.new(0, 10)
                })
                
                Items["Liner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 1, 0, 0),
                    Size = UDim2.new(1, 2, 0, 2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})
                
                Library:Create("UIGradient", {
                    Parent = Items["Liner"].Instance,
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(110, 10, 20)),
                        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 10, 20))
                    })
                })

                Items["Glow"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Liner"].Instance,
                    ImageColor3 = Library.Theme["Accent"],
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = 0.800000011920929,
                    Size = UDim2.new(1, 25, 1, 25),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                }):AddToTheme({ImageColor3 = 'Accent'})
                
                Items["Inline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    Size = UDim2.new(0, 0, 0, 25),
                    Position = UDim2.new(0, 0, 0, 6),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Inline"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Inline"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Items["Holder"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Inline"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })
                
                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Watermark.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Accent'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Title"].Instance,
                    PaddingBottom = UDim.new(0, 2)
                })

                Watermark.Items = Items 
            end

            function Watermark:SetVisibility(Bool)
                Items["Watermark"].Instance.Visible = Bool
            end

            function Watermark:SetText(Text)
                Items["Title"].Instance.Text = tostring(Text)
            end
            
            function Watermark:Add(Text)
                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    Size = UDim2.new(0, 1, 1, -10),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                local NewItem = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Text,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})

                function NewItem:SetText(Text)
                    NewItem.Instance.Text = tostring(Text)
                end

                function NewItem:SetVisibility(Bool)
                    NewItem.Instance.Visible = Bool
                end

                return NewItem
            end

            Self.Watermark = Watermark
            return setmetatable(Watermark, Library)
        end

        local KeybindTweenInfo = TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- this is only for the keybind list and should not be used anywhere else
        
        Library.KeybindList = function(Self)
            local KeybindList = {
                Items = {},
                Keys = {}
            }
        
            local Items = {} do
                Items["KeybindList"] = Library:Create("Frame", {
                    Name = "\0", 
                    Parent = Library.Holder.Instance, 
                    AnchorPoint = Vector2.new(0, 0.5), 
                    Position = UDim2.new(0, 10, 0.5, 0), 
                    Size = UDim2.new(0, 34, 0, 53), 
                    ClipsDescendants = true, 
                    BorderSizePixel = 0, 
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = "Background"})

                Items["KeybindList"]:MakeDraggable()
        
                Library:Create("UIStroke", {
                    Parent = Items["KeybindList"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Border"], 
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = "Border"})

                Library:Create("UIStroke", {
                    Parent = Items["KeybindList"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = "Outline"})
        
                Library:Create("UIPadding", {
                    Parent = Items["KeybindList"].Instance, 
                    PaddingTop = UDim.new(0, 10), 
                    PaddingBottom = UDim.new(0, 12), 
                    PaddingRight = UDim.new(0, 10), 
                    PaddingLeft = UDim.new(0, 10)
                })
        
                Items["Liner"] = Library:Create("Frame", {
                    Parent = Items["KeybindList"].Instance, 
                    AnchorPoint = Vector2.new(1, 0), 
                    Position = UDim2.new(1, 1, 0, 0), 
                    Size = UDim2.new(1, 2, 0, 2), 
                    BorderSizePixel = 0, 
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = "Accent"})
        
                Items["Glow"] = Library:Create("ImageLabel", {
                    Parent = Items["Liner"].Instance, 
                    ImageColor3 = Library.Theme["Accent"], 
                    ScaleType = Enum.ScaleType.Slice, 
                    ImageTransparency = 0.8, 
                    Size = UDim2.new(1, 25, 1, 25), 
                    AnchorPoint = Vector2.new(0.5, 0.5), 
                    Image = "http://www.roblox.com/asset/?id=18245826428", 
                    BackgroundTransparency = 1, 
                    Position = UDim2.new(0.5, 0, 0.5, 0), 
                    BorderSizePixel = 0, 
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                }):AddToTheme({ImageColor3 = "Accent"})
        
                Items["Inline"] = Library:Create("Frame", {
                    Parent = Items["KeybindList"].Instance, 
                    Size = UDim2.new(0, 8, 0, 25), 
                    Position = UDim2.new(0, 0, 0, 6), 
                    ClipsDescendants = true,
                    BorderSizePixel = 0, 
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = "Inline"})
        
                Library:Create("UIStroke", {
                    Parent = Items["Inline"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = "Outline"})

                Library:Create("UIStroke", {
                    Parent = Items["Inline"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Border"], 
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = "Border"})
        
                Items["Content"] = Library:Create("Frame", {
                    Parent = Items["Inline"].Instance, 
                    BackgroundTransparency = 1, 
                    Position = UDim2.new(0, 0, 0, 0), 
                    Size = UDim2.new(0, 0, 0, 25), 
                    BorderSizePixel = 0
                })
            end
        
            Library.KeyList = KeybindList
            Self.KeybindList = KeybindList
        
            function KeybindList:SetVisibility(Bool)
                Items["KeybindList"].Instance.Visible = Bool
            end
        
            function KeybindList:UpdateSize()
                local Width = 0
                local Y = 6
                local Count = 0
        
                for Index, Value in KeybindList.Keys do
                    if Value.Showing then
                        local RowHeight = 14
        
                        Value.Object.Instance.Visible = true
                        Width = math.max(Width, Value.Object.Instance.TextBounds.X)
        
                        Value.Object:Tween({Position = UDim2.new(0, 8, 0, Y), Size = UDim2.new(0, Value.Object.Instance.TextBounds.X, 0, RowHeight), TextTransparency = 0}, KeybindTweenInfo)
        
                        Y += RowHeight + 4
                        Count += 1
                    end
                end
        
                local TargetHeight = Count > 0 and math.max(25, Y + 5) or 25
        
                Items["Content"].Instance.Size = UDim2.new(0, Width, 0, TargetHeight)
        
                Items["Inline"]:Tween({Size = UDim2.new(0, Width + 14, 0, TargetHeight)}, KeybindTweenInfo)
                Items["KeybindList"]:Tween({Size = UDim2.new(0, Width + 34, 0, TargetHeight + 28)}, KeybindTweenInfo)

                local ActiveKeys = { }

                for Index, Value in KeybindList.Keys do
                    if Value.Showing then
                        table.insert(ActiveKeys, Value.Object.Instance.Text)
                    end
                end
        
                if #ActiveKeys == 0 then 
                    Items["KeybindList"].Instance.Visible = false
                else
                    Items["KeybindList"].Instance.Visible = true
                end
            end
        
            function KeybindList:Add(Name, Mode, Key)
                local NewKeyText = Library:Create("TextLabel", {
                    Parent = Items["Content"].Instance, 
                    FontFace = Library.Font, 
                    TextSize = Library.FontSize, 
                    TextColor3 = Library.Theme["Text"], 
                    Text = Name .. " - " .. Mode .. " [" .. Key .. "]", 
                    BackgroundTransparency = 1, 
                    BorderSizePixel = 0, 
                    Size = UDim2.new(0, 0, 0, 14), 
                    Position = UDim2.new(0, -8, 0, 6), 
                    TextTransparency = 1, 
                    Visible = false, 
                    TextYAlignment = Enum.TextYAlignment.Center, 
                    TextXAlignment = Enum.TextXAlignment.Left
                }):AddToTheme({TextColor3 = "Text"})
        
                local CanShow = true
        
                local NewKey = {
                    Object = NewKeyText,
                    Showing = false
                }
        
                table.insert(KeybindList.Keys, NewKey)
        
                function NewKey:SetVis(Bool)
                    CanShow = Bool

                    if not Bool then
                        NewKey:SetStatus(false)
                    end
                end
        
                function NewKey:Set(Name, Mode, Key)
                    NewKey.Object.Instance.Text = Name .. " - " .. Mode .. " [" .. Key .. "]"

                    KeybindList:UpdateSize()
                end
        
                function NewKey:SetStatus(Bool)
                    Bool = Bool and CanShow
        
                    if NewKey.Showing == Bool then
                        return
                    end
        
                    NewKey.Showing = Bool
        
                    if Bool then
                        NewKeyText.Instance.Visible = true
                        NewKeyText.Instance.Position = UDim2.new(0, 0, 0, NewKeyText.Instance.Position.Y.Offset)
                        NewKeyText.Instance.TextTransparency = 1
        
                        KeybindList:UpdateSize()
                    else
                        NewKeyText:Tween({Position = UDim2.new(0, 0, 0, NewKeyText.Instance.Position.Y.Offset), TextTransparency = 1}, KeybindTweenInfo)
        
                        KeybindList:UpdateSize()
        
                        task.delay(KeybindTweenInfo.Time, function()
                            if not NewKey.Showing then
                                NewKeyText.Instance.Visible = false
                            end
                        end)
                    end
                end
        
                return NewKey
            end
        
            KeybindList:UpdateSize()
        
            return setmetatable(KeybindList, Library)
        end

        local NotifTweenInfo = TweenInfo.new(Library.NotifAnimation.Time, Enum.EasingStyle[Library.NotifAnimation.Style], Enum.EasingDirection[Library.NotifAnimation.Direction])

        Library.Notification = function(Self, Name, Duration, Color)
            Duration = Duration or 5
            Color = Color or Library.Theme.Accent
        
            local Notification = {
                Duration = Duration,
                Removing = false,
                Items = {}
            }
        
            local Padding = 8
            local Spacing = 8
        
            local function UpdatePositions()
                local Y = GuiInset + Padding + 5
            
                for Index, Value in Library.Notifications do
                    local Height = Value.Items["Notification"].Instance.AbsoluteSize.Y
            
                    Value.Items["Notification"]:Tween({Position = UDim2.new(0, Padding, 0, Y)}, NotifTweenInfo)
            
                    Y += Height + Spacing
                end
            end
        
            local Items = {} do
                Items["Notification"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.NotifHolder.Instance,
                    Size = UDim2.new(0, 0, 0, 25),
                    AnchorPoint = Vector2.new(0, 0),
                    Position = UDim2.new(0, -260, 0, GuiInset + Padding + 5),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = "Inline"})
        
                Library:Create("UIStroke", {
                    Name = "\0", 
                    Parent = 
                    Items["Notification"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Border"], 
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = "Border"})

                Library:Create("UIStroke", {
                    Name = "\0", 
                    Parent = Items["Notification"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = "Outline"})
        
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })
        
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Notification"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Name,
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 3, 0.5, -1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = "Text"})
        
                Items["Liner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    Position = UDim2.new(0, -8, 0, 0),
                    Size = UDim2.new(0, 1, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color
                })
        
                Items["DurationLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    Position = UDim2.new(0, -8, 0, 0),
                    Size = UDim2.new(1, 16, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color
                })
        
                Notification.Items = Items
            end
        
            local FadeNotification = function(Transparency) -- cant use fadedescendants because that one saves the transparency and it breaks and looks really gay 
                Items["Notification"]:Tween({BackgroundTransparency = Transparency}, NotifTweenInfo)
        
                for _, Value in Items["Notification"].Instance:GetDescendants() do
                    if Value:IsA("TextLabel") then
                        Library:Tween({TextTransparency = Transparency}, NotifTweenInfo, Value)
                    elseif Value:IsA("Frame") then
                        Library:Tween({BackgroundTransparency = Transparency}, NotifTweenInfo, Value)
                    elseif Value:IsA("UIStroke") then
                        Library:Tween({Transparency = Transparency}, NotifTweenInfo, Value)
                    end
                end
            end
        
            table.insert(Library.Notifications, 1, Notification)
        
            task.wait()
        
            local Width = Items["Notification"].Instance.AbsoluteSize.X
            local Height = Items["Notification"].Instance.AbsoluteSize.Y
        
            Items["Notification"].Instance.Size = UDim2.new(0, Width, 0, Height)
            Items["Notification"].Instance.AutomaticSize = Enum.AutomaticSize.None
            Items["Notification"].Instance.BackgroundTransparency = 1
        
            for Index, Value in Items["Notification"].Instance:GetDescendants() do
                if Value:IsA("TextLabel") then
                    Value.TextTransparency = 1
                elseif Value:IsA("Frame") then
                    Value.BackgroundTransparency = 1
                elseif Value:IsA("UIStroke") then
                    Value.Transparency = 1
                end
            end
        
            UpdatePositions()
            FadeNotification(0)
        
            Items["DurationLiner"]:Tween({Size = UDim2.new(0, 0, 0, 1)}, TweenInfo.new(Duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out))
        
            task.spawn(function()
                local Tick = tick()
        
                while tick() - Tick < Duration and not Notification.Removing do
                    task.wait(0.05)
                end
        
                if Notification.Removing then return end
        
                Notification.Removing = true
        
                if not Library then return end 

                for Index, Value in Library.Notifications do
                    if Value == Notification then
                        table.remove(Library.Notifications, Index)
                        break
                    end
                end
        
                Items["Notification"]:Tween({Position = UDim2.new(0, -(Width + Padding + 20), 0, Items["Notification"].Instance.Position.Y.Offset)}, NotifTweenInfo)

                FadeNotification(1)
        
                task.delay(NotifTweenInfo.Time, function()
                    Items["Notification"].Instance:Destroy()
                    UpdatePositions()
                end)
            end)
        
            return Notification
        end
        
        Library.Window = function(Self, Params)
            Params = Params or { }

            local Window = {
                Name = Params.Name or Params.name or "Window",

                IsOpen = true,
                Pages = { },
                Items = { }
            }

            local Items = { } do 
                if IsMobile then 
                    Library:Create("UIScale", {
                        Parent = Library.Holder.Instance,
                        Scale = 0.7
                    })
                end

                Items["Outline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = UDim2.new(0, 613, 0, 453),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})

                Items["Outline"]:MakeDraggable()
                Items["Outline"]:MakeResizeable(Vector2.new(Items["Outline"].Instance.AbsoluteSize.X, Items["Outline"].Instance.AbsoluteSize.Y))
                
                Items["Outline2"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Outline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Outline2"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                --[[
                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Background"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Window.Name,
                    Position = UDim2.new(0, 8, 0, 8),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Accent'})
                --]]
                
                Items["Liner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Size = UDim2.new(1, 0, 0, 2),
                    Position = UDim2.new(0, 0, 0, 30),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})
                
                Library:Create("UIGradient", {
                    Parent = Items["Liner"].Instance,
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(110, 10, 20)),
                        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 10, 20))
                    })
                })

                Items["Glow"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Liner"].Instance,
                    ImageColor3 = Library.Theme["Accent"],
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = 0.800000011920929,
                    Size = UDim2.new(1, 8, 1, 8),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                }):AddToTheme({ImageColor3 = 'Accent'})
                
                Items["Pages"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(1, -110, 0, 30),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(),
                    AutomaticCanvasSize = Enum.AutomaticSize.X,
                    ScrollingDirection = Enum.ScrollingDirection.X,
                    ScrollBarThickness = 3,
                    ScrollBarImageColor3 = Library.Theme["Accent"],
                    ScrollBarImageTransparency = 0.25,
                    ElasticBehavior = Enum.ElasticBehavior.Never,
                    ScrollingEnabled = true
                }):AddToTheme({ScrollBarImageColor3 = 'Accent'})

                Items["TabFade"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 38, 0, 30),
                    BackgroundColor3 = Library.Theme["Background"],
                    BorderSizePixel = 0,
                    Active = false,
                    ZIndex = 4
                }):AddToTheme({BackgroundColor3 = 'Background'})
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["TabFade"].Instance,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(1, 0.05)
                    })
                })

                Items["MoreTabsHint"] = Library:Create("TextLabel", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -3, 0, 15),
                    Size = UDim2.new(0, 16, 0, 30),
                    FontFace = Library.Font,
                    Text = "\u{203A}",
                    TextSize = Library.FontSize + 12,
                    TextColor3 = Library.Theme["Accent"],
                    TextTransparency = 0.1,
                    Active = false,
                    ZIndex = 6
                }):AddToTheme({TextColor3 = 'Accent'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Pages"].Instance,
                    PaddingBottom = UDim.new(0, 4),
                    PaddingRight = UDim.new(0, 46),
                    PaddingLeft = UDim.new(0, 22)
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Pages"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 12),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                -- ZRHUB: mouse wheel scrolls the tab row sideways (PC); touch drag is native (mobile)
                do
                    local PagesSF = Items["Pages"].Instance
                    local WF = PagesSF.MouseWheelForward:Connect(function()
                        PagesSF.CanvasPosition = Vector2.new(math.max(PagesSF.CanvasPosition.X - 70, 0), 0)
                    end)
                    local WB = PagesSF.MouseWheelBackward:Connect(function()
                        PagesSF.CanvasPosition = Vector2.new(PagesSF.CanvasPosition.X + 70, 0)
                    end)
                    table.insert(Library.Connections, WF)
                    table.insert(Library.Connections, WB)
                end

                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0, 30),
                    ClipsDescendants = true,
                    Size = UDim2.new(1, 0, 1, -30),
                    BorderSizePixel = 0
                })

                Window.Items = Items
            end

            local Debounce = false

            function Window:SetOpen(Bool)
                if Debounce then 
                    return 
                end

                for Index, Value in Window.Pages do 
                    if Value.Debounce then 
                        return 
                    end
                end

                Debounce = true 

                Window.IsOpen = Bool
                Items["Outline"]:FadeDescendants(Bool, function()
                    Debounce = false
                end)

                for Index, Value in Library.OpenFrames do 
                    Value:SetOpen(false)
                end
            end

            function Window:Center()
                task.wait()
                local Outline = Items["Outline"].Instance
                local Scale = Library:GetScreenScale()
                local Screen = Outline.Parent.AbsoluteSize / Scale
                local Size = Outline.AbsoluteSize / Scale
                Outline.AnchorPoint = Vector2.new(0, 0)
                Outline.Position = UDim2.new(0, math.floor((Screen.X - Size.X) / 2), 0, math.floor((Screen.Y - Size.Y) / 2))
            end

            Library:Connect(UserInputService.InputBegan, function(Input)
                if tostring(Input.KeyCode) == Library.MenuKeybind or tostring(Input.UserInputType) == Library.MenuKeybind then
                    if UserInputService:GetFocusedTextBox() then
                        return
                    end

                    Window:SetOpen(not Window.IsOpen)
                end
            end)

            -- the title animation logic below
            local OffsetX = 30
            local OffsetY = 12

            if Params.Icon then
                Items["Icon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Image = Params.Icon,
                    Position = UDim2.new(0, 7, 0, 5),
                    Size = UDim2.new(0, 20, 0, 20),
                    ScaleType = Enum.ScaleType.Fit
                })
                Library:Create("UICorner", { Parent = Items["Icon"].Instance, CornerRadius = UDim.new(0, 4) })
            else
                OffsetX = 8
            end
            local Width = 7 -- this would be the gap between each letter

            local WaveHeight = 4
            local WaveSpeed =  2.5
            local WaveSpacing = 0.25

            local Letters = { } -- try not to make the title too long since every letter is created individually for the animation

            for Index = 1, #Window.Name do 
                local Letter = Window.Name:sub(Index, Index)

                local NewLetter = Library:Create("TextLabel",{
                    Name = "\0",
                    Size = UDim2.new(0, Width, 0, 0),
                    Position = UDim2.new(0, OffsetX + ((Index - 1) * Width), 0, OffsetY),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Text = Letter,
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Background"].Instance
                }):AddToTheme({TextColor3 = 'Accent'})

                Letters[Index] = {
                    LetterInstance = NewLetter,
                    X = OffsetX + ((Index - 1) * Width),
                    Y = OffsetY
                }
            end

            Library:Connect(RunService.RenderStepped, function()
                local Tick = tick()

                for Index, Value in Letters do 
                    local OffsetY = math.sin((Tick * WaveSpeed) - (Index * WaveSpacing)) * WaveHeight

                    Value.LetterInstance.Instance.Position = UDim2.new(0, Value.X, 0, Value.Y + OffsetY)
                end
            end)            

            Window:Center()
            return setmetatable(Window, Library)
        end

        local PageInfo = TweenInfo.new(Library.TabAnimation.Time, Enum.EasingStyle[Library.TabAnimation.Style], Enum.EasingDirection[Library.TabAnimation.Direction])

        Library.Page = function(Self, Params)
            Params = Params or { }

            local Page = {
                Name = Params.Name or Params.name or "Page",

                Window = Self,
                ColumnsData = { },
                Items = { },
                Active = false,
                Debounce = false
            }

            local Items = { } do 
                Items["Inactive"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Page.Window.Items["Pages"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = Page.Name,
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 0, 0, 20),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Inactive Text'})

                Items["Inactive"].Instance.TextSize = Library.FontSize
                if Params.Icon then
                    local Icon = Library:GetIcon(Params.Icon)
                    if Icon then
                        Library:Create("UIPadding", {
                            Name = "\0",
                            Parent = Items["Inactive"].Instance,
                            PaddingLeft = UDim.new(0, 18)
                        })
                        Items["Icon"] = Library:Create("ImageLabel", {
                            Name = "\0",
                            Parent = Items["Inactive"].Instance,
                            BackgroundTransparency = 1,
                            BorderSizePixel = 0,
                            ClipsDescendants = false,
                            AnchorPoint = Vector2.new(0, 0.5),
                            Position = UDim2.new(0, -16, 0.5, 0),
                            Size = UDim2.new(0, 15, 0, 15),
                            Image = Icon.Url or Icon.Image or (Icon.Id and ("rbxassetid://" .. tostring(Icon.Id))) or "",
                            ImageRectOffset = Icon.ImageRectOffset or Vector2.zero,
                            ImageRectSize = Icon.ImageRectSize or Vector2.zero,
                            ImageColor3 = Library.Theme["Inactive Text"]
                        }):AddToTheme({ImageColor3 = 'Inactive Text'})
                        if not (Icon.Url or Icon.Image or Icon.Id) then
                            Items["Icon"].Instance.Visible = false
                        end
                    end
                end

                Items["Underline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Inactive"].Instance,
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = UDim2.new(0.5, 0, 1, 3),
                    Size = UDim2.new(0, 0, 0, 2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})         
                
                Items["Page"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.UnusedHolder.Instance,
                    BackgroundTransparency = 1,
                    Visible = false,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Padding = UDim.new(0, 11),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalFlex = Enum.UIFlexAlignment.Fill
                })
                
                Items["LeftColumn"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 100, 0, 100),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0)
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["LeftColumn"].Instance,
                    Padding = UDim.new(0, 15),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["LeftColumn"].Instance,
                    PaddingTop = UDim.new(0, 19),
                    PaddingBottom = UDim.new(0, 15),
                    PaddingRight = UDim.new(0, 2),
                    PaddingLeft = UDim.new(0, 10)
                })                

                Items["RightColumn"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 100, 0, 100),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0)
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["RightColumn"].Instance,
                    Padding = UDim.new(0, 15),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["RightColumn"].Instance,
                    PaddingTop = UDim.new(0, 19),
                    PaddingBottom = UDim.new(0, 15),
                    PaddingRight = UDim.new(0, 10),
                    PaddingLeft = UDim.new(0, 2)
                })

                Page.ColumnsData[1] = Items["LeftColumn"]
                Page.ColumnsData[2] = Items["RightColumn"]

                Page.Items = Items
            end

            Items["Inactive"]:OnHover(function()
                if Page.Active then return end 
                
                Items["Inactive"]:Tween({TextColor3 = Library.Theme.Text})
                if Items["Icon"] then Items["Icon"]:Tween({ImageColor3 = Library.Theme.Text}) end
            end, function()
                if Page.Active then return end 
                
                Items["Inactive"]:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                if Items["Icon"] then Items["Icon"]:Tween({ImageColor3 = Library.Theme["Inactive Text"]}) end
            end)

            function Page:Turn()
                local Old = Page.Window.Current 

                if Old == Page then 
                    return 
                end

                if Page.Debounce then 
                    return
                end

                if Old and Old.Debounce then 
                    return 
                end

                Page.Debounce = true 
                
                if Old then 
                    Old.Items["Page"].Instance.Position = UDim2.new(0, 0, 0, 0)
                    Old.Items["Inactive"]:ChangeItemTheme({TextColor3 = "Inactive Text"})
                    Old.Items["Inactive"]:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                    if Old.Items["Icon"] then
                        Old.Items["Icon"]:ChangeItemTheme({ImageColor3 = "Inactive Text"})
                        Old.Items["Icon"]:Tween({ImageColor3 = Library.Theme["Inactive Text"]})
                    end
                    if Old.Items["Underline"] then
                        Old.Items["Underline"]:Tween({Size = UDim2.new(0, 0, 0, 2)})
                    end

                    Old.Items["Page"]:Tween({Position = UDim2.new(-1, 0, 0, 0)}, PageInfo)

                    Old.Items["Page"]:FadeDescendants(false, function()
                        Old.Items["Page"].Instance.Parent = Library.UnusedHolder.Instance
                    end)

                    Old.Active = false
                end

                Items["Page"].Instance.Position = UDim2.new(1, 0, 0, 0)
                
                Items["Page"].Instance.Parent = Page.Window.Items["Content"].Instance
                Items["Page"].Instance.Visible = true
                Items["Page"]:FadeDescendants(true, function()
                    Page.Debounce = false
                end)

                Items["Inactive"]:ChangeItemTheme({TextColor3 = "Accent"})
                Items["Inactive"]:Tween({TextColor3 = Library.Theme["Accent"]})
                if Items["Icon"] then
                    Items["Icon"]:ChangeItemTheme({ImageColor3 = "Accent"})
                    Items["Icon"]:Tween({ImageColor3 = Library.Theme["Accent"]})
                end
                Items["Underline"]:Tween({Size = UDim2.new(1, 0, 0, 2)})

                Items["Page"]:Tween({Position = UDim2.new(0, 0, 0, 0)}, PageInfo)

                Page.Window.Current = Page
                Page.Active = true
            end

            Items["Inactive"]:Connect("MouseButton1Down", function()
                Page:Turn()
            end)

            if #Page.Window.Pages == 0 then 
                Page:Turn()
            end

            table.insert(Page.Window.Pages, Page)
            return setmetatable(Page, Library)
        end

        Library.Section = function(Self, Params)
            Params = Params or { } 

            local Section = {
                Name = Params.Name or Params.name or "Section",
                Side = Params.Side or Params.side or 1,

                Window = Self.Window,
                Page = Self,
                Items = { },
            }

            local Items = { } do 
                Items["Section"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Section.Page.ColumnsData[Section.Side].Instance,
                    Size = UDim2.new(1, 0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Section"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Section.Name,
                    Position = UDim2.new(0, 9, 0, -2),
                    Size = UDim2.new(0, 0, 0, 1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Text"].Instance,
                    PaddingRight = UDim.new(0, 4),
                    PaddingLeft = UDim.new(0, 4)
                })
                
                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0, 10),
                    Size = UDim2.new(1, -16, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    PaddingBottom = UDim.new(0, 8)
                })                

                Section.Items = Items
            end 

            function Section:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            return setmetatable(Section, Library)
        end

        Library.Toggle = function(Self, Params)
            Params = Params or { }

            local Toggle = {
                Name = Params.Name or Params.name or "Toggle",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or false,
                Callback = Params.Callback or Params.callback or function() end,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = false,
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Toggle.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Toggle"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 12),
                    BorderSizePixel = 0
                })
                
                Items["Outline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Toggle"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.new(0, 9, 0, 9),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["Indicator"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Outline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element 2"]
                }):AddToTheme({BackgroundColor3 = 'Element 2'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Indicator"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Toggle"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Toggle.Name,
                    Position = UDim2.new(0, 18, 0, -1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})       
                
                Items["SubElements"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Toggle"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["SubElements"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })                
            
                Toggle.Items = Items
            end

            Items["Toggle"]:OnHover(function()
                if Toggle.Value then return end 
                Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                if Toggle.Value then return end 
                Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme["Element 2"]})
            end)

            function Toggle:Set(Bool)
                Toggle.Value = Bool 

                if Bool then 
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Accent"})
                    Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme.Accent})
                else
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Element 2"})
                    Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme["Element 2"]})
                end

                Flags[Toggle.Flag] = Bool
                Library:SafeCall(Toggle.Callback, Bool)
            end

            function Toggle:SetVisibility(Bool)
                Items["Toggle"].Instance.Visible = Bool 
            end

            function Toggle:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Toggle:Colorpicker(Data)
                Data = Data or { }

                local Colorpicker = {
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Toggle.Name),
                    Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                    Callback = Data.Callback or Data.callback or function() end,
                    Alpha = Data.Alpha or Data.alpha or 0,

                    Window = Toggle.Window,
                    Page = Toggle.Page,
                    Section = Toggle.Section,
                }

                local NewColorpicker, ColorpickerItems = Library:CreateColorpicker({
                    Parent = Items["SubElements"],
                    Page = Colorpicker.Page,
                    Section = Colorpicker.Section,
                    Flag = Colorpicker.Flag,
                    Default = Colorpicker.Default,
                    Callback = Colorpicker.Callback,
                    Alpha = Colorpicker.Alpha
                })

                return NewColorpicker
            end

            function Toggle:Keybind(Data)
                Data = Data or { }

                local Keybind = {
                    Name = Data.Name or Data.name or Toggle.Name,
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Toggle.Name),
                    Default = Data.Default or Data.default or nil,
                    Callback = Data.Callback or Data.callback or function() end,
                    Mode = Data.Mode or Data.mode or "Toggle",

                    Window = Toggle.Window,
                    Page = Toggle.Page,
                    Section = Toggle.Section,
                }

                local NewKeybind, KeybindItems = Library:CreateKeybind({
                    Parent = Items["SubElements"],
                    Name = Keybind.Name,
                    Page = Keybind.Page,
                    Section = Keybind.Section,
                    Flag = Keybind.Flag,
                    Default = Keybind.Default,
                    Mode = Keybind.Mode,
                    Callback = Keybind.Callback
                })

                return NewKeybind
            end

            Items["Toggle"]:Connect("MouseButton1Down", function()
                Toggle:Set(not Toggle.Value)
            end)

            Toggle:Set(Toggle.Default)

            SetFlags[Toggle.Flag] = function(Value)
                Toggle:Set(Value)
            end

            return setmetatable(Toggle, Library)
        end

        Library.Button = function(Self, Params)
            Params = Params or { }

            local Button = {
                Name = Params.Name or Params.name or "Button",
                Callback = Params.Callback or Params.callback or function() end,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Button.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Button"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["Inline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Button"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["RealButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Inline"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealButton"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["RealButton"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Button.Name,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, -1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 2
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["Accent"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RealButton"].Instance,
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})                

                Button.Items = Items
            end

            Items["RealButton"]:OnHover(function()
                Items["RealButton"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["RealButton"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            function Button:Press()
                pcall(function() -- i have to do this so it doesnt error on unload
                    Library:SafeCall(Button.Callback)

                    Items["Accent"]:Tween({BackgroundTransparency = 0, Size = UDim2.new(1, 0, 1, 0)})
                    task.wait(Library.Animation.Time - 0.1)
                    Items["Accent"]:Tween({BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0)})
                end)
            end

            function Button:SetVisibility(Bool)
                Items["Button"].Instance.Visible = Bool
            end

            function Button:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            Items["RealButton"]:Connect("MouseButton1Down", function()
                Button:Press()
            end)

            return setmetatable(Button, Library)
        end

        Library.Slider = function(Self, Params)
            Params = Params or { }

            local Slider = {
                Name = Params.Name or Params.name or "Slider",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or 0,
                Min = Params.Min or Params.min or 0,
                Max = Params.Max or Params.max or 100,
                Callback = Params.Callback or Params.callback or function() end,
                Decimals = Params.Decimals or Params.decimals or 1,
                Suffix = Params.Suffix or Params.suffix or "",

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = 0,
                Sliding = false,
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Slider.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Slider"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 30),
                    BorderSizePixel = 0
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Slider.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["RealSliderOutline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 9),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["RealSlider"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["RealSliderOutline"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element 2"]
                }):AddToTheme({BackgroundColor3 = 'Element 2'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["AccentHolder"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0
                })
                
                Items["Accent"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["AccentHolder"].Instance,
                    Size = UDim2.new(0.5, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Accent"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = "2.5",
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 1, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Inactive Text'})                

                Slider.Items = Items 
            end

            Items["RealSlider"]:OnHover(function()
                Items["RealSlider"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["RealSlider"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            function Slider:Set(Value)
                Slider.Value = Library:Round(math.clamp(Value, Slider.Min, Slider.Max), Slider.Decimals)

                Items["Accent"]:Tween({Size = UDim2.new((Slider.Value - Slider.Min) / (Slider.Max - Slider.Min), 0, 1, 0)}, TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
                Items["Value"].Instance.Text = string.format("%s%s", Slider.Value, Slider.Suffix)

                Flags[Slider.Flag] = Slider.Value
                Library:SafeCall(Slider.Callback, Slider.Value)
            end

            function Slider:SetVisibility(Bool)
                Items["Slider"].Instance.Visible = Bool
            end

            function Slider:GetSize(Input)
                local SizeX = (Input.Position.X - Items["RealSlider"].Instance.AbsolutePosition.X) / Items["RealSlider"].Instance.AbsoluteSize.X
                local Value = ((Slider.Max - Slider.Min) * SizeX) + Slider.Min

                return Value
            end

            function Slider:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            local InputChanged 
            
            Items["RealSlider"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Items["Value"]:Tween({TextColor3 = Library.Theme.Text})
                    Slider.Sliding = true

                    local Value = Slider:GetSize(Input)

                    Slider:Set(Value)

                    if InputChanged then
                        return
                    end

                    InputChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            Items["Value"]:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                            Slider.Sliding = false

                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if Slider.Sliding then
                        local Value = Slider:GetSize(Input)

                        Slider:Set(Value)
                    end
                end
            end)

            Slider:Set(Slider.Default)

            SetFlags[Slider.Flag] = function(Value)
                Slider:Set(Value)
            end

            return setmetatable(Slider, Library)
        end

        Library.Dropdown = function(Self, Params)
            Params = Params or { }

            local Dropdown = {
                Name = Params.Name or Params.name or "Dropdown",
                OptionItems = Params.Items or Params.items or { },
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Multi = Params.Multi or Params.multi or false,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = { },
                Options = { },
                IsOpen = false,
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Dropdown.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Dropdown"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 40),
                    BorderSizePixel = 0
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Dropdown"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Dropdown.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["RealDropdownOutline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Dropdown"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["Inline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["RealDropdownOutline"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["RealDropdown"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Inline"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Icon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    ImageColor3 = Library.Theme["Accent"],
                    AnchorPoint = Vector2.new(1, 0.5),
                    Image = "rbxassetid://98057726606591",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -1, 0.5, -1),
                    Size = UDim2.new(0, 16, 0, 16),
                    BorderSizePixel = 0
                }):AddToTheme({ImageColor3 = 'Accent'})
                
                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["RealDropdown"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "none",
                    Size = UDim2.new(1, -24, 0, 0),
                    Position = UDim2.new(0, 4, 0.5, -1),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Text'})          
                
                Items["OptionHolder"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.Holder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 200, 0, 50),
                    Position = UDim2.new(0, 792, 0, 649),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    PaddingTop = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Dropdown.Items = Items 
            end

            Items["RealDropdown"]:OnHover(function()
                Items["RealDropdown"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["RealDropdown"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            function Dropdown:Set(Value)
                if Dropdown.Multi then 
                    if type(Value) ~= "table" then 
                        return
                    end

                    Dropdown.Value = Value

                    for Index, Value in Value do
                        local OptionData = Dropdown.Options[Value]
                         
                        if not OptionData then
                            continue
                        end

                        OptionData.IsSelected = true 
                        OptionData:ToggleState("Active")
                    end

                    Flags[Dropdown.Flag] = Value
                    Items["Value"].Instance.Text = table.concat(Value, ", ")
                else
                    if not Dropdown.Options[Value] then
                        return
                    end

                    local OptionData = Dropdown.Options[Value]

                    Dropdown.Value = Value

                    for Index, Value in Dropdown.Options do
                        if Value ~= OptionData then
                            Value.IsSelected = false 
                            Value:ToggleState("Inactive")
                        else
                            Value.IsSelected = true 
                            Value:ToggleState("Active")
                        end
                    end

                    Flags[Dropdown.Flag] = Value
                    Items["Value"].Instance.Text = Value
                end

                Library:SafeCall(Dropdown.Callback, Dropdown.Value)
            end

            function Dropdown:Add(Value)
                local OptionButton = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["OptionHolder"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = Value,
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Inactive Text'})

                local OptionData = {
                    Button = OptionButton,
                    Name = Value,
                    IsSelected = false
                }

                OptionButton:OnHover(function()
                    if OptionData.IsSelected then return end 

                    OptionButton:Tween({TextColor3 = Library.Theme.Text})
                end, function()
                    if OptionData.IsSelected then return end 

                    OptionButton:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                end)
                
                function OptionData:ToggleState(Value)
                    if Value == "Active" then
                        OptionButton:ChangeItemTheme({TextColor3 = "Accent"})
                        OptionButton:Tween({TextColor3 = Library.Theme.Accent})
                    else
                        OptionButton:ChangeItemTheme({TextColor3 = "Inactive Text"})
                        OptionButton:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                    end
                end

                function OptionData:Set()
                    Library:Thread(function()
                        Items["Value"]:Tween({TextTransparency = 1})
                        task.wait(0.1)
                        Items["Value"]:Tween({TextTransparency = 0})
                    end)

                    OptionData.IsSelected = not OptionData.IsSelected

                    if Dropdown.Multi then 
                        local Index = table.find(Dropdown.Value, OptionData.Name)

                        if Index then 
                            table.remove(Dropdown.Value, Index)
                        else
                            table.insert(Dropdown.Value, OptionData.Name)
                        end

                        OptionData:ToggleState(Index and "Inactive" or "Active")

                        Flags[Dropdown.Flag] = Dropdown.Value

                        local TextFormat = #Dropdown.Value > 0 and table.concat(Dropdown.Value, ", ") or "none"
                        Items["Value"].Instance.Text = TextFormat
                    else
                        if OptionData.IsSelected then 
                            Dropdown.Value = OptionData.Name
                            Flags[Dropdown.Flag] = OptionData.Name

                            OptionData.IsSelected = true
                            OptionData:ToggleState("Active")

                            for Index, Value in Dropdown.Options do 
                                if Value ~= OptionData then
                                    Value.IsSelected = false 
                                    Value:ToggleState("Inactive")
                                end
                            end

                            Items["Value"].Instance.Text = OptionData.Name
                        else
                            Dropdown.Value = nil
                            Flags[Dropdown.Flag] = nil

                            OptionData.IsSelected = false
                            OptionData:ToggleState("Inactive")

                            Items["Value"].Instance.Text = "none"
                        end
                    end

                    Library:SafeCall(Dropdown.Callback, Dropdown.Value)
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Remove(Option)
                if Dropdown.Options[Option] then
                    Dropdown.Options[Option].Button.Instance:Destroy()
                    Dropdown.Options[Option] = nil
                end
            end

            function Dropdown:Refresh(List)
                for Index, Value in Dropdown.Options do 
                    Dropdown:Remove(Value.Name)
                end

                for Index, Value in List do 
                    Dropdown:Add(Value)
                end
            end

            function Dropdown:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Dropdown:SetVisibility(Bool)
                Items["Dropdown"].Instance.Visible = Bool 
            end

            local Debounce = false 
            local OptionHolder = Items["OptionHolder"].Instance
            local RealDropdown = Items["RealDropdown"].Instance

            local IsSettings = Dropdown.Section and Dropdown.Section.IsSettings

            function Dropdown:SetOpen(Bool)
                if Debounce then 
                    return 
                end

                Dropdown.IsOpen = Bool

                Debounce = true 
                
                if Dropdown.IsOpen then 
                    Items["OptionHolder"].Instance.Visible = true

                    local Scale = Library:GetScreenScale()
                    OptionHolder.Position = Library:PopupPosition(RealDropdown, OptionHolder, 0)
                    OptionHolder.Size = UDim2.new(0, RealDropdown.AbsoluteSize.X / Scale, 0, 0)
                    
                    Items["OptionHolder"]:Tween({
                        Position = Library:PopupPosition(RealDropdown, OptionHolder, 10)
                    })
                    
                    Items["OptionHolder"]:FadeDescendants(true, function()
                        Debounce = false 
                    end)

                    for Index, Value in Library.OpenFrames do 
                        if Value ~= IsSettings and not Params.Parent then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Dropdown] = Dropdown 
                else
                    Items["OptionHolder"]:Tween({
                        Position = Library:PopupPosition(RealDropdown, OptionHolder, -10)
                    })

                    Items["OptionHolder"]:FadeDescendants(false, function()
                        Debounce = false
                    end)

                    if Library.OpenFrames[Dropdown] then 
                        Library.OpenFrames[Dropdown] = nil
                    end
                end

                local Descendants = OptionHolder:GetDescendants()
                table.insert(Descendants, OptionHolder)

                for Index, Value in Descendants do 
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if not Params.Parent then
                        Value.ZIndex = Dropdown.IsOpen and Library.ZIndexOrder.OptionHolder or 1
                    else
                        Value.ZIndex = Dropdown.IsOpen and Library.ZIndexOrder.OptionHolder + 3 or 1
                    end
                end
            end

            Items["OptionHolder"]:VisibleCheck()

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if Dropdown.IsOpen and not Items["OptionHolder"]:IsMouseOverFrame() then
                        Dropdown:SetOpen(false)
                    end
                end
            end)

            Items["RealDropdown"]:Connect("MouseButton1Down", function()
                Dropdown:SetOpen(not Dropdown.IsOpen)
            end)

            for Index, Value in Dropdown.OptionItems do 
                Dropdown:Add(Value)
            end

            Dropdown:Set(Dropdown.Default)

            SetFlags[Dropdown.Flag] = function(Value)
                Dropdown:Set(Value)
            end

            return setmetatable(Dropdown, Library)
        end

        Library.List = function(Self, Params)
            Params = Params or { }

            local List = {
                OptionItems = Params.Items or Params.items or { },
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Multi = Params.Multi or Params.multi or false,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = { },
                Options = { },
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = List.Section.Items["Content"]
            end

            local Items = { } do 
                Items["List"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 200),
                    BorderSizePixel = 0
                })
                
                Items["SearchOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["List"].Instance,
                    Size = UDim2.new(1, 0, 0, 20),
                    Active = true,
                    Selectable = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["SearchInline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SearchOutline"].Instance,
                    Active = true,
                    Position = UDim2.new(0, 1, 0, 1),
                    Selectable = true,
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["SearchBackground"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SearchInline"].Instance,
                    ClipsDescendants = true,
                    Size = UDim2.new(1, -2, 1, -2),
                    Position = UDim2.new(0, 1, 0, 1),
                    Selectable = true,
                    Active = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["SearchBackground"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Input"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["SearchBackground"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    PlaceholderText = "Search..",
                    Size = UDim2.new(1, -8, 0, 0),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    Position = UDim2.new(0, 4, 0.5, -1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ClearTextOnFocus = false,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Text', PlaceholderColor3 = 'Inactive Text'})
                
                Items["ListOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["List"].Instance,
                    Position = UDim2.new(0, 0, 0, 25),
                    Size = UDim2.new(1, 0, 1, -25),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["ListInline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ListOutline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["ListBackground"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ListInline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["ListBackground"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Holder"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["ListBackground"].Instance,
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    ScrollBarImageColor3 = Library.Theme["Accent"],
                    MidImage = "rbxassetid://81680855285439",
                    ScrollBarThickness = 2,
                    Size = UDim2.new(1, -16, 1, -16),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0, 8),
                    BottomImage = "rbxassetid://81680855285439",
                    TopImage = "rbxassetid://81680855285439"
                }):AddToTheme({ScrollBarImageColor3 = 'Accent'})
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    PaddingBottom = UDim.new(0, 8)
                })                

                List.Items = Items 
            end

            function List:Set(Value)
                if List.Multi then 
                    if type(Value) ~= "table" then 
                        return
                    end

                    List.Value = Value

                    for Index, Value in Value do
                        local OptionData = List.Options[Value]
                         
                        if not OptionData then
                            continue
                        end

                        OptionData.IsSelected = true 
                        OptionData:ToggleState("Active")
                    end

                    Flags[List.Flag] = Value
                else
                    if not List.Options[Value] then
                        return
                    end

                    local OptionData = List.Options[Value]

                    List.Value = Value

                    for Index, Value in List.Options do
                        if Value ~= OptionData then
                            Value.IsSelected = false 
                            Value:ToggleState("Inactive")
                        else
                            Value.IsSelected = true 
                            Value:ToggleState("Active")
                        end
                    end

                    Flags[List.Flag] = Value
                end

                Library:SafeCall(List.Callback, List.Value)
            end

            function List:Add(Value)
                local OptionButton = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = Value,
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Inactive Text'})

                local OptionData = {
                    Button = OptionButton,
                    Name = Value,
                    IsSelected = false
                }

                OptionButton:OnHover(function()
                    if OptionData.IsSelected then return end 

                    OptionButton:Tween({TextColor3 = Library.Theme.Text})
                end, function()
                    if OptionData.IsSelected then return end 

                    OptionButton:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                end)
                
                function OptionData:ToggleState(Value)
                    if Value == "Active" then
                        OptionButton:ChangeItemTheme({TextColor3 = "Accent"})
                        OptionButton:Tween({TextColor3 = Library.Theme.Accent})
                    else
                        OptionButton:ChangeItemTheme({TextColor3 = "Inactive Text"})
                        OptionButton:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                    end
                end

                function OptionData:Set()
                    OptionData.IsSelected = not OptionData.IsSelected

                    if List.Multi then 
                        local Index = table.find(List.Value, OptionData.Name)

                        if Index then 
                            table.remove(List.Value, Index)
                        else
                            table.insert(List.Value, OptionData.Name)
                        end

                        OptionData:ToggleState(Index and "Inactive" or "Active")

                        Flags[List.Flag] = List.Value
                    else
                        if OptionData.IsSelected then 
                            List.Value = OptionData.Name
                            Flags[List.Flag] = OptionData.Name

                            OptionData.IsSelected = true
                            OptionData:ToggleState("Active")

                            for Index, Value in List.Options do 
                                if Value ~= OptionData then
                                    Value.IsSelected = false 
                                    Value:ToggleState("Inactive")
                                end
                            end
                        else
                            List.Value = nil
                            Flags[List.Flag] = nil

                            OptionData.IsSelected = false
                            OptionData:ToggleState("Inactive")
                        end
                    end

                    Library:SafeCall(List.Callback, List.Value)
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                List.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function List:Remove(Option)
                if List.Options[Option] then
                    List.Options[Option].Button.Instance:Destroy()
                    List.Options[Option] = nil
                end
            end

            function List:Refresh(NewList)
                for Index, Value in List.Options do 
                    List:Remove(Value.Name)
                end

                for Index, Value in NewList do 
                    List:Add(Value)
                end
            end

            function List:SetVisibility(Bool)
                Items["List"].Instance.Visible = Bool 
            end

            for Index, Value in List.OptionItems do 
                List:Add(Value)
            end

            Items["Input"]:Connect("Changed", function(Property)
                if Property == "Text" then
                    for Index, Value in List.Options do
                        if string.find(string.lower(Value.Name), string.lower(Items["Input"].Instance.Text)) then
                            Value.Button.Instance.Visible = true
                        else
                            Value.Button.Instance.Visible = false
                        end
                    end
                end
            end)

            List:Set(List.Default)

            SetFlags[List.Flag] = function(Value)
                List:Set(Value)
            end

            return setmetatable(List, Library)
        end

        Library.Label = function(Self, Params)
            Params = Params or { }

            local Label = {
                Name = Params.Name or Params.name or "Label",

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Label.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Label"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 12),
                    BorderSizePixel = 0
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Label"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Label.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["SubElements"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Label"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["SubElements"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })                

                Label.Items = Items 
            end

            function Label:SetVisibility(Bool)
                Items["Label"].Instance.Visible = Bool 
            end

            function Label:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Label:Colorpicker(Data)
                Data = Data or { }

                local Colorpicker = {
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Label.Name),
                    Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                    Callback = Data.Callback or Data.callback or function() end,
                    Alpha = Data.Alpha or Data.alpha or 0,

                    Window = Label.Window,
                    Page = Label.Page,
                    Section = Label.Section,
                }

                local NewColorpicker, ColorpickerItems = Library:CreateColorpicker({
                    Parent = Items["SubElements"],
                    Page = Colorpicker.Page,
                    Section = Colorpicker.Section,
                    Flag = Colorpicker.Flag,
                    Default = Colorpicker.Default,
                    Callback = Colorpicker.Callback,
                    Alpha = Colorpicker.Alpha
                })

                return NewColorpicker
            end

            function Label:Keybind(Data)
                Data = Data or { }

                local Keybind = {
                    Name = Data.Name or Data.name or Label.Name,
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Label.Name),
                    Default = Data.Default or Data.default or nil,
                    Callback = Data.Callback or Data.callback or function() end,
                    Mode = Data.Mode or Data.mode or "Toggle",

                    Window = Label.Window,
                    Page = Label.Page,
                    Section = Label.Section,
                }

                local NewKeybind, KeybindItems = Library:CreateKeybind({
                    Parent = Items["SubElements"],
                    Name = Keybind.Name,
                    Page = Keybind.Page,
                    Section = Keybind.Section,
                    Flag = Keybind.Flag,
                    Default = Keybind.Default,
                    Mode = Keybind.Mode,
                    Callback = Keybind.Callback
                })

                return NewKeybind
            end

            Label:SetText(Label.Name)

            return setmetatable(Label, Library)
        end

        Library.Textbox = function(Self, Params)
            Params = Params or { }

            local Textbox = {
                Name = Params.Name or Params.name or "Textbox",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Finished = Params.Finished or Params.finished or false,
                Placeholder = Params.Placeholder or Params.placeholder or "",
                Numeric = Params.Numeric or Params.numeric or false,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,
                Value = "",

                Items = { },
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Textbox.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Textbox"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 40),
                    BorderSizePixel = 0
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Textbox"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Textbox.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["Outline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Textbox"].Instance,
                    Active = true,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 20),
                    Selectable = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["Inline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Outline"].Instance,
                    Active = true,
                    Position = UDim2.new(0, 1, 0, 1),
                    Selectable = true,
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Inline"].Instance,
                    ClipsDescendants = true,
                    Size = UDim2.new(1, -2, 1, -2),
                    Position = UDim2.new(0, 1, 0, 1),
                    Selectable = true,
                    Active = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Input"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Background"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    PlaceholderText = Textbox.Placeholder,
                    Size = UDim2.new(1, -8, 0, 0),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    Position = UDim2.new(0, 4, 0.5, -1),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    CursorPosition = -1,
                    ClearTextOnFocus = false,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Text', PlaceholderColor3 = 'Inactive Text'})                

                Textbox.Items = Items
            end

            Items["Background"]:OnHover(function()
                Items["Background"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["Background"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            function Textbox:SetVisibility(Bool)
                Items["Textbox"].Instance.Visible = Bool
            end

            function Textbox:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Textbox:Set(Value)
                if Textbox.Numeric and string.len(tostring(Value)) > 0 and not tonumber(Value) then
                    Value = Textbox.Value
                end

                Textbox.Value = Value
                Items["Input"].Instance.Text = Value
                Flags[Textbox.Flag] = Value

                Library:SafeCall(Textbox.Callback, Value)
            end

            if Textbox.Finished then 
                Items["Input"]:Connect("FocusLost", function(Bool)
                    if Bool then
                        Textbox:Set(Items["Input"].Instance.Text)
                    end
                end)
            else
                Items["Input"]:Connect("Changed", function(Property)
                    if Property == "Text" then
                        Textbox:Set(Items["Input"].Instance.Text)
                    end
                end)
            end

            Textbox:Set(Textbox.Default)

            SetFlags[Textbox.Flag] = function(Value)
                Textbox:Set(Value)
            end
            
            return setmetatable(Textbox, Library)
        end

        Library.Init = function(Self)
            local SettingsPage = Self:Page({Name = "settings", Icon = "settings"}) do 
                local ThemingSection = SettingsPage:Section({Name = "Theming", Side = 2}) do
                    for Index, Value in Library.Theme do 
                        ThemingSection:Label({Name = Index}):Colorpicker({
                            Name = Index,
                            Flag = Index.."Theming",
                            Default = Value,
                            Callback = function(Value)
                                Library.Theme[Index] = Value
                                Library:ChangeTheme(Index, Value)
                            end
                        })
                    end

                    local ThemeSelected 
                    local ThemeName
                    local ThemesFolder = Library.Directory .. Library.Folders.Themes .. "/"

                    local ThemesDropdown = ThemingSection:Dropdown({
                        Name = "Themes",
                        Flag = "Themes",
                        Default = "",
                        Items = { },
                        Callback = function(Value)
                            ThemeSelected = Value
                        end
                    })

                    ThemingSection:Textbox({
                        Name = "Theme name",
                        Flag = "ThemeName",
                        Default = "",
                        Callback = function(Value)
                            ThemeName = Value
                        end
                    })

                    ThemingSection:Button({
                        Name = "Save",
                        Callback = function()
                            if ThemeName then 
                                if ThemeName == "" then 
                                    return
                                end

                                if isfile(ThemesFolder .. ThemeName .. ".json") then 
                                    Library:Notification("Saved theme "..ThemeName, 3, Library.Theme.Accent)
                                    writefile(ThemesFolder .. ThemeName .. ".json", Library:GetConfig())
                                    return
                                end

                                writefile(ThemesFolder .. ThemeName .. ".json", Library:GetConfig())
                                Library:GetThemesList(ThemesDropdown)
                                Library:Notification("Created theme "..ThemeName, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    ThemingSection:Button({
                        Name = "Load",
                        Callback = function()
                            if ThemeSelected then 
                                if not isfile(ThemesFolder .. ThemeSelected .. ".json") then
                                    Library:Notification("Theme does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                local Success, Error = Library:LoadConfig(readfile(ThemesFolder .. ThemeSelected .. ".json"))

                                if Success then 
                                    Library:Notification("Loaded theme "..ThemeSelected .. " succesfully", 3, Library.Theme.Accent)
                                else
                                    Library:Notification("Failed to load theme "..ThemeSelected .. " report this to the devs: "..Error, 3, Color3.fromRGB(255, 0, 0))
                                end
                            end
                        end
                    })

                    ThemingSection:Button({
                        Name = "Delete",
                        Callback = function()
                            if ThemeSelected then 
                                if not isfile(ThemesFolder .. ThemeSelected .. ".json") then
                                    Library:Notification("Theme does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                delfile(ThemesFolder .. ThemeSelected .. ".json")
                                Library:GetThemesList(ThemesDropdown)
                                Library:Notification("Deleted theme "..ThemeSelected, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    Library:GetThemesList(ThemesDropdown)
                end
                
                local MenuSection = SettingsPage:Section({Name = "Menu", Side = 2}) do
                    MenuSection:Button({Name = "Exit", Callback = function()
                        Library:Exit()
                    end})

                    MenuSection:Label({ Name = "Menu Keybind" }):Keybind({
                        Name = "Menu Keybind",
                        Flag = "MenuKeybind",
                        Default = Library.MenuKeybind,
                        Mode = "Toggle",
                        Callback = function(Value)
                            Library.MenuKeybind = Library.Flags["MenuKeybind"].Key
                        end
                    })

                    if Self.Watermark then
                        MenuSection:Toggle({
                            Name = "Watermark",
                            Flag = "Watermark",
                            Default = true,
                            Callback = function(Value)
                                Self.Watermark:SetVisibility(Value)
                            end
                        })
                    end

                    if Self.KeybindList then 
                        MenuSection:Toggle({
                            Name = "Keybind list",
                            Flag = "Keybind list",
                            Default = true,
                            Callback = function(Value)
                                Self.KeybindList:SetVisibility(Value)
                            end
                        })
                    end
                end

                local ConfigName 
                local ConfigSelected 
                local ConfigsFolder = Library.Directory .. Library.Folders.Configs .. "/"

                local ConfigsSection = SettingsPage:Section({Name = "Profiles", Side = 1}) do
                    local ConfigsList = ConfigsSection:List({
                        Flag = "Configs",
                        Items = { },
                        Multi = false,
                        Callback = function(Value)
                            ConfigSelected = Value
                        end
                    })

                    ConfigsSection:Textbox({
                        Name = "Config name",
                        Flag = "ConfigName",
                        Placeholder = "Config name",
                        Callback = function(Value)
                            ConfigName = Value 
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Create",
                        Callback = function()
                            if ConfigName then 
                                if ConfigName == "" then 
                                    return
                                end

                                if isfile(ConfigsFolder .. ConfigName .. ".json") then 
                                    Library:Notification("Config with the name "..ConfigName.." already exists", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                writefile(ConfigsFolder .. ConfigName .. ".json", Library:GetConfig())
                                Library:GetConfigsList(ConfigsList)
                                Library:Notification("Created config "..ConfigName, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Load",
                        Callback = function()
                            if ConfigSelected then 
                                if not isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                    Library:Notification("Config does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                local Success, Error = Library:LoadConfig(readfile(ConfigsFolder .. ConfigSelected .. ".json"))

                                if Success then 
                                    Library:Notification("Loaded config "..ConfigSelected .. " succesfully", 3, Library.Theme.Accent)
                                else
                                    Library:Notification("Failed to load config "..ConfigSelected .. " report this to the devs: "..Error, 3, Color3.fromRGB(255, 0, 0))
                                end
                            end
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Delete",
                        Callback = function()
                            if ConfigSelected then 
                                if not isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                    Library:Notification("Config does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                delfile(ConfigsFolder .. ConfigSelected .. ".json")
                                Library:GetConfigsList(ConfigsList)
                                Library:Notification("Deleted config "..ConfigSelected, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Overwrite",
                        Callback = function()
                            if ConfigSelected then 
                                if not isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                    Library:Notification("Config does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                writefile(ConfigsFolder .. ConfigSelected .. ".json", Library:GetConfig())
                                Library:Notification("Overwrote config "..ConfigSelected, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    Library:GetConfigsList(ConfigsList)
                end


            end
        end
    end
end

getgenv().Library = Library
-- (library ready)
    return Library
end)()

do
-- ════════ bridge: the script talks to this (Obsidian style), this drives the red UI ════════
local ZR_RedWin
local ZR_ICON = "rbxthumb://type=Asset&id=129949624640047&w=150&h=150"
local ZR_UnloadFns = {}
local ZR_DepBoxes = {}

local function ZR_strip(s)
    return (tostring(s or ""):gsub("<[^>]+>", ""))
end

local function ZR_keyOf(name)
    if typeof(name) == "EnumItem" then return name end
    if type(name) ~= "string" or name == "" or name == "None" then return "None" end
    local ok, k = pcall(function() return Enum.KeyCode[name] end)
    if ok and k then return k end
    local ok2, m = pcall(function() return Enum.UserInputType[name] end)
    return ok2 and m or "None"
end

Library = {
    Options = {},
    Toggles = {},
    Unloaded = false,
    Toggled = true,
    CornerRadius = 3,
    ShowCustomCursor = false,
}
Options = Library.Options
Toggles = Library.Toggles
pcall(function()
    getgenv().Library = Library
    getgenv().Options = Options
    getgenv().Toggles = Toggles
end)

Library.Scheme = setmetatable({}, {
    __index = function(_, k)
        local T = ZR_Red.Theme
        if k == "BackgroundColor" then return T["Background"]
        elseif k == "MainColor" then return T["Inline"]
        elseif k == "AccentColor" then return T["Accent"]
        elseif k == "OutlineColor" then return T["Outline"]
        elseif k == "FontColor" then return T["Text"]
        elseif k == "Font" then return ZR_Red.Font
        end
    end,
})
for _, k in ipairs({ "MainColor", "BackgroundColor", "AccentColor", "OutlineColor", "FontColor" }) do
    Library[k] = Library.Scheme[k]
end

-- screen for the script's own overlays (hit notifications etc.)
do
    local sg = Instance.new("ScreenGui")
    sg.Name = "\0"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 100
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() sg.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not sg.Parent then sg.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") end
    Library.ScreenGui = sg
    local kf = Instance.new("Frame")
    kf.Visible = false
    kf.BackgroundTransparency = 1
    kf.Parent = sg
    Library.KeybindFrame = kf
end

do
    local realExit = ZR_Red.Exit
    ZR_Red.Exit = function(self, ...)
        if not Library.Unloaded then
            Library.Unloaded = true
            for _, f in ipairs(ZR_UnloadFns) do pcall(f) end
            pcall(function() Library.ScreenGui:Destroy() end)
        end
        return realExit(self, ...)
    end
end

function Library:OnUnload(fn) table.insert(ZR_UnloadFns, fn) end
function Library:Unload() pcall(function() ZR_Red:Exit() end) end
function Library:Toggle(v)
    pcall(function()
        if v == nil then v = not ZR_RedWin.IsOpen end
        if ZR_RedWin.IsOpen ~= v then ZR_RedWin:SetOpen(v) end
    end)
end
function Library:SetNotifySide() end
function Library:AddToRegistry() end
function Library:Notify(c, t)
    c = type(c) == "table" and c or { Description = tostring(c), Time = t }
    local title, desc = ZR_strip(c.Title), ZR_strip(c.Description)
    local text = (title ~= "" and desc ~= "") and (title .. "  -  " .. desc) or (title ~= "" and title or desc)
    pcall(function() ZR_Red:Notification(text, tonumber(c.Time) or 4, ZR_Red.Theme.Accent) end)
end

-- watermark
local ZR_WM, ZR_WMText
function Library:SetWatermark(text)
    pcall(function() if ZR_WMText then ZR_WMText:SetText(ZR_strip(text)) end end)
end
function Library:SetWatermarkVisibility(v)
    pcall(function() if ZR_WM then ZR_WM:SetVisibility(v == true) end end)
end

-- shown-when boxes
function Library:UpdateDependencyBoxes()
    for _, d in ipairs(ZR_DepBoxes) do pcall(d.__update) end
end

local function ZR_wrap(F, cb, conv)
    return function(v)
        if conv then v = conv(v) end
        F.Value = v
        if not F.__ready or F.__mute then return end
        for _, f in ipairs(F.__changed) do pcall(f, v) end
        if F.Changed then pcall(F.Changed, v) end
        if cb then
            local ok, err = pcall(cb, v)
            if not ok then warn("[ZRHUB] " .. tostring(err)) end
        end
        Library:UpdateDependencyBoxes()
    end
end

local function ZR_newF(holder)
    local F = { __changed = {}, __ready = false, __mute = false, __visible = true }
    function F:OnChanged(fn) table.insert(F.__changed, fn) end
    function F:SetVisible(v)
        F.__visible = v == true
        pcall(function() F.__el:SetVisibility(v == true) end)
    end
    function F:Display() end
    function F:SetDisabled() end
    if holder then table.insert(holder, F) end
    return F
end

local function ZR_addKey(holder, id, cfg, onChange)
    local K = { Toggled = false, Mode = cfg.Mode or "Toggle", Value = cfg.Default or "None" }
    local last = false
    local ok, kb = pcall(function()
        return holder:Keybind({
            Name = ZR_strip(cfg.Text or "Keybind"),
            Flag = id,
            Default = ZR_keyOf(cfg.Default),
            Mode = (cfg.Mode == "Hold" or cfg.Mode == "Always") and cfg.Mode or "Toggle",
            Callback = function(state)
                state = state == true
                K.Toggled = state
                if state ~= last then
                    last = state
                    pcall(onChange, state)
                end
            end,
        })
    end)
    K.__el = ok and kb or nil
    function K:GetState() return K.Toggled end
    function K:SetValue() end
    function K:OnClick() end
    function K:OnChanged() end
    Options[id] = K
    return K
end

local function ZR_addColor(holder, id, cfg)
    local C = { Value = cfg.Default or Color3.new(1, 1, 1), Transparency = cfg.Transparency or 0, __changed = {} }
    local ok, cp = pcall(function()
        return holder:Colorpicker({
            Name = ZR_strip(cfg.Title or "Color"),
            Flag = id,
            Default = C.Value,
            Callback = function(col)
                C.Value = col
                if cfg.Callback then pcall(cfg.Callback, col) end
                for _, f in ipairs(C.__changed) do pcall(f, col) end
            end,
        })
    end)
    C.__el = ok and cp or nil
    function C:SetValueRGB(col) pcall(function() C.__el:Set(col, 0) end) end
    function C:SetValue(col) C:SetValueRGB(col) end
    function C:OnChanged(fn) table.insert(C.__changed, fn) end
    Options[id] = C
    return C
end

-- builds the add-functions for one section (a groupbox, a tabbox tab or a shown-when box)
local function ZR_makeAdders(sec, list)
    local B = {}

    -- expose the red-lib section's content frame so callers that parent raw
    -- Instances into the groupbox (e.g. the MM2 crosshair picker grid) work.
    B.__sec = sec
    pcall(function() B.Container = sec.Items["Content"].Instance end)

    function B:AddToggle(id, cfg)
        cfg = cfg or {}
        local F = ZR_newF(list)
        F.Text = cfg.Text
        F.__el = sec:Toggle({
            Name = ZR_strip(cfg.Text),
            Flag = id,
            Default = cfg.Default == true,
            Callback = ZR_wrap(F, cfg.Callback, function(v) return v == true end),
        })
        F.Value = F.__el.Value == true
        F.__ready = true
        F.__hasKey = false
        function F:SetValue(v) F.__el:Set(v == true) end
        function F:AddKeyPicker(kid, kcfg)
            kcfg = kcfg or {}
            F.__hasKey = true
            if kid == "MenuKeybind" then return F end
            ZR_addKey(F.__el, kid, kcfg, function(state)
                if kcfg.SyncToggleState == false then
                    if kcfg.Callback then pcall(kcfg.Callback, state) end
                else
                    F:SetValue(not F.Value)
                    if kcfg.Callback then pcall(kcfg.Callback, F.Value) end
                end
            end)
            return F
        end
        function F:AddColorPicker(cid, ccfg)
            ZR_addColor(F.__el, cid, ccfg or {})
            return F
        end
        -- every toggle gets a keybind
        task.defer(function()
            if not F.__hasKey then
                F:AddKeyPicker(id .. "_ZRKey", { Default = "None", Mode = "Toggle", Text = cfg.Text })
            end
        end)
        Toggles[id] = F
        return F
    end

    function B:AddSlider(id, cfg)
        cfg = cfg or {}
        local F = ZR_newF(list)
        local r = tonumber(cfg.Rounding) or 0
        local mn, mx = tonumber(cfg.Min) or 0, tonumber(cfg.Max) or 100
        F.Suffix = cfg.Suffix or ""
        F.Min, F.Max = mn, mx
        F.__el = sec:Slider({
            Name = ZR_strip(cfg.Text),
            Flag = id,
            Min = mn,
            Max = mx,
            Default = math.clamp(tonumber(cfg.Default) or mn, mn, mx),
            Decimals = r > 0 and 10 ^ -r or 1,
            Suffix = F.Suffix,
            Callback = ZR_wrap(F, cfg.Callback),
        })
        F.Value = F.__el.Value
        F.__ready = true
        function F:SetValue(v) F.__el:Set(tonumber(v) or F.Value) end
        local function redraw()
            F.__mute = true
            pcall(function()
                F.__el.Suffix = F.Suffix or ""
                F.__el:Set(F.__el.Value)
            end)
            F.__mute = false
        end
        function F:Display() redraw() end
        function F:SetMin(a) F.Min = a; F.__el.Min = a; redraw() end
        function F:SetMax(b) F.Max = b; F.__el.Max = b; redraw() end
        Options[id] = F
        return F
    end

    function B:AddDropdown(id, cfg)
        cfg = cfg or {}
        local F = ZR_newF(list)
        local multi = cfg.Multi == true
        local values = cfg.Values or {}
        local default = cfg.Default
        if multi then
            local l = {}
            if type(default) == "table" then
                for k, v in pairs(default) do
                    if type(k) == "number" then table.insert(l, v) elseif v then table.insert(l, k) end
                end
            elseif type(default) == "string" then
                l = { default }
            end
            default = l
        else
            if type(default) == "number" and values[default] ~= nil then default = values[default] end
            if default == nil or not table.find(values, default) then
                default = (not cfg.AllowNull) and values[1] or nil
            end
        end
        local function toSet(v)
            if not multi then return v end
            local set = {}
            if type(v) == "table" then
                for k, x in pairs(v) do
                    if type(k) == "number" then set[x] = true       -- array form {"A","B"}
                    elseif x then set[k] = true end                 -- set form {A=true}
                end
            end
            return set
        end
        F.Multi = multi
        F.__el = sec:Dropdown({
            Name = ZR_strip(cfg.Text),
            Flag = id,
            Items = values,
            Default = default or "",
            Multi = multi,
            Callback = ZR_wrap(F, cfg.Callback, toSet),
        })
        F.Value = toSet(F.__el.Value)
        if not multi and F.Value == "" then F.Value = nil end
        F.Values = values
        F.__ready = true
        function F:SetValue(v)
            if multi then
                local l = {}
                for k, on in pairs(type(v) == "table" and v or {}) do
                    if type(k) == "number" then table.insert(l, on) elseif on then table.insert(l, k) end
                end
                F.__el:Set(l)
            else
                F.__el:Set(v)
            end
        end
        function F:SetValues(newList)
            F.Values = newList or {}
            pcall(function() F.__el:Refresh(F.Values) end)
        end
        function F:AddValues(more)
            for _, v in ipairs(more or {}) do table.insert(F.Values, v) end
            F:SetValues(F.Values)
        end
        Options[id] = F
        return F
    end

    function B:AddInput(id, cfg)
        cfg = cfg or {}
        local F = ZR_newF(list)
        F.__el = sec:Textbox({
            Name = ZR_strip(cfg.Text),
            Flag = id,
            Default = tostring(cfg.Default or ""),
            Placeholder = tostring(cfg.Placeholder or ""),
            Numeric = cfg.Numeric == true,
            Finished = cfg.Finished ~= false,
            Callback = ZR_wrap(F, cfg.Callback),
        })
        F.Value = F.__el.Value
        F.__ready = true
        function F:SetValue(v) F.__el:Set(tostring(v)) end
        Options[id] = F
        return F
    end
    B.AddTextbox = B.AddInput

    function B:AddButton(a, b)
        local text, func
        if type(a) == "table" then text, func = a.Text, a.Func or a.Callback else text, func = a, b end
        local F = ZR_newF(list)
        F.__el = sec:Button({
            Name = ZR_strip(text),
            Callback = function()
                if func then
                    local ok, err = pcall(func)
                    if not ok then warn("[ZRHUB] " .. tostring(err)) end
                end
            end,
        })
        function F:AddButton(...) return B:AddButton(...) end
        return F
    end

    function B:AddLabel(a, wrap)
        local text = type(a) == "table" and (a.Text or "") or a
        if type(a) == "table" then wrap = a.DoesWrap end
        local F = ZR_newF(list)
        F.__el = sec:Label({ Name = ZR_strip(text) })
        if wrap then
            pcall(function()
                local items = F.__el.Items
                local holderFrame = items["Label"].Instance
                local lbl = items["Text"].Instance
                holderFrame.AutomaticSize = Enum.AutomaticSize.Y
                lbl.AutomaticSize = Enum.AutomaticSize.Y
                lbl.Size = UDim2.new(1, -4, 0, 12)
                lbl.TextWrapped = true
            end)
        end
        function F:SetText(t) pcall(function() F.__el:SetText(ZR_strip(t)) end) end
        function F:AddKeyPicker(kid, kcfg)
            kcfg = kcfg or {}
            if kid == "MenuKeybind" then return F end
            ZR_addKey(F.__el, kid, kcfg, function(state)
                if kcfg.Callback then pcall(kcfg.Callback, state) end
            end)
            return F
        end
        function F:AddColorPicker(cid, ccfg)
            ZR_addColor(F.__el, cid, ccfg or {})
            return F
        end
        return F
    end

    function B:AddDivider() return {} end

    function B:AddDependencyBox()
        local D = { __elements = {}, __deps = {}, __parent = list and list.__dep or nil }
        D.__elements.__dep = D
        local adders = ZR_makeAdders(sec, D.__elements)
        for k, v in pairs(adders) do D[k] = v end
        local function wanted(el, val)
            if el == nil then return true end
            local cur = el.Value
            if type(cur) == "table" then return cur[val] == true end
            return cur == val
        end
        function D.__shown()
            if D.__parent and not D.__parent.__shown() then return false end
            for _, dep in ipairs(D.__deps) do
                if not wanted(dep[1], dep[2]) then return false end
            end
            return true
        end
        function D.__update()
            local show = D.__shown()
            for _, el in ipairs(D.__elements) do
                if el.SetVisible then pcall(el.SetVisible, el, show) end
            end
        end
        function D:SetupDependencies(deps)
            D.__deps = deps or {}
            for _, dep in ipairs(D.__deps) do
                local el = dep[1]
                if type(el) == "table" and el.OnChanged then
                    pcall(function() el:OnChanged(function() D.__update() end) end)
                end
            end
            D.__update()
            task.defer(D.__update)
        end
        table.insert(ZR_DepBoxes, D)
        -- elements added later still follow the box
        task.defer(D.__update)
        return D
    end

    function B:AddUIPassthrough(_, cfg)
        local holderFrame = Instance.new("Frame")
        holderFrame.Name = "\0"
        holderFrame.BackgroundTransparency = 1
        holderFrame.ClipsDescendants = true
        holderFrame.Size = UDim2.new(1, 0, 0, tonumber(cfg and cfg.Height) or 100)
        if cfg and cfg.Instance then cfg.Instance.Parent = holderFrame end
        holderFrame.Parent = sec.Items["Content"].Instance
        local P = {}
        function P:SetHeight(h) holderFrame.Size = UDim2.new(1, 0, 0, h) end
        return P
    end

    return B
end

local function ZR_section(page, name, side)
    return ZR_makeAdders(page:Section({ Name = ZR_strip(name), Side = side }), nil)
end

local ZR_TAB_ICONS = {
    combat = "swords", character = "person-standing", visuals = "eye", world = "earth",
    misc = "circle-ellipsis", settings = "settings", credits = "info",
}

function Library:CreateWindow(cfg)
    ZR_RedWin = ZR_Red:Window({ Name = "ZRHUB", Icon = ZR_ICON })
    Library.__win = ZR_RedWin
    -- keep Library.Toggled + a Visible flag in step with the menu
    local holder = Instance.new("Frame")
    holder.Visible = true
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.new()
    holder.Parent = Library.ScreenGui
    local realSetOpen = ZR_RedWin.SetOpen
    ZR_RedWin.SetOpen = function(self, b)
        realSetOpen(self, b)
        Library.Toggled = ZR_RedWin.IsOpen == true
        holder.Visible = Library.Toggled
    end
    Library.Toggled = ZR_RedWin.IsOpen ~= false
    pcall(function()
        ZR_WM = ZR_RedWin:Watermark({ Name = "ZRHUB" })
        ZR_WMText = ZR_WM:Add((cfg and type(cfg.Footer) == "string" and cfg.Footer ~= "" and cfg.Footer) or "ZRHUB")
    end)

    local W = { MainFrame = holder, Holder = holder }
    function W:AddTab(name, icon)
        local lname = string.lower(tostring(name))
        if lname == "ui settings" then lname = "settings" end
        icon = ZR_TAB_ICONS[lname] or icon
        local page = ZR_RedWin:Page({ Name = lname, Icon = icon })
        if lname == "settings" then ZR_Red.__SettingsPage = page end
        local T = {}
        function T:AddLeftGroupbox(n) return ZR_section(page, n, 1) end
        function T:AddRightGroupbox(n) return ZR_section(page, n, 2) end
        function T:AddGroupbox(n) return ZR_section(page, type(n) == "table" and n.Name or n, 1) end
        local function tabbox(side)
            local TB = {}
            local first
            function TB:AddTab(tn)
                tn = tostring(tn or "")
                local label = first and (first .. " - " .. tn) or tn
                first = first or tn
                return ZR_section(page, label, side)
            end
            return TB
        end
        function T:AddLeftTabbox() return tabbox(1) end
        function T:AddRightTabbox() return tabbox(2) end
        function T:AddTabbox(c) return tabbox((type(c) == "table" and c.Side == 2) and 2 or 1) end
        function T:UpdateWarningBox(opts)
            opts = opts or {}
            local col
            pcall(function() col = page.Items and page.Items.LeftColumn and page.Items.LeftColumn.Instance end)
            if not col then pcall(function() col = page.Items and page.Items.RightColumn and page.Items.RightColumn.Instance end) end
            if not col then return end
            if not T.__warnFrame then
                local f = Instance.new("Frame")
                f.Name = "\0"
                f.BackgroundColor3 = Color3.fromRGB(32, 14, 16)
                f.BackgroundTransparency = 0.15
                f.BorderSizePixel = 0
                f.Size = UDim2.new(1, 0, 0, 0)
                f.AutomaticSize = Enum.AutomaticSize.Y
                f.LayoutOrder = -1000
                f.Parent = col
                Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)
                local st = Instance.new("UIStroke", f)
                st.Color = Color3.fromRGB(225, 29, 46)
                st.Transparency = 0.15
                local pad = Instance.new("UIPadding", f)
                pad.PaddingTop = UDim.new(0, 6) pad.PaddingBottom = UDim.new(0, 6)
                pad.PaddingLeft = UDim.new(0, 8) pad.PaddingRight = UDim.new(0, 8)
                local lbl = Instance.new("TextLabel")
                lbl.Name = "\0"
                lbl.BackgroundTransparency = 1
                lbl.Size = UDim2.new(1, 0, 0, 0)
                lbl.AutomaticSize = Enum.AutomaticSize.Y
                lbl.FontFace = ZR_Red.Font or Font.fromEnum(Enum.Font.GothamMedium)
                lbl.TextSize = 13
                lbl.TextColor3 = Color3.fromRGB(255, 78, 90)
                lbl.TextWrapped = true
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = f
                T.__warnFrame = f
                T.__warnLbl = lbl
            end
            T.__warnLbl.Text = ((opts.Title and opts.Title ~= "") and (opts.Title .. ": ") or "") .. (opts.Text or "")
            T.__warnFrame.Visible = opts.Visible ~= false
        end
        function T:SetWarning() end
        return T
    end
    return W
end

-- Toggle + Lock bar (Obsidian style), left side of the screen
function ZR_AddOpenButton()
    local Players = game:GetService("Players")
    local UIS = game:GetService("UserInputService")
    local TS = game:GetService("TweenService")
    local T = ZR_Red.Theme
    local face = ZR_Red.Font or Font.fromEnum(Enum.Font.Arial)

    local gui = Instance.new("ScreenGui")
    gui.Name = "\0"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not gui.Parent then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

    local bar = Instance.new("Frame")
    bar.AnchorPoint = Vector2.new(0, 0.5)
    bar.Position = UDim2.new(0, 12, 0.5, 0)
    bar.Size = UDim2.new(0, 0, 0, 32)
    bar.AutomaticSize = Enum.AutomaticSize.X
    bar.BackgroundColor3 = T["Inline"]
    bar.BorderSizePixel = 0
    bar.Parent = gui
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 5)
    local outline = Instance.new("UIStroke")
    outline.Color = T["Outline"]
    outline.Parent = bar
    local content = Instance.new("Frame")
    content.BackgroundTransparency = 1
    content.Size = UDim2.new(0, 0, 1, 0)
    content.AutomaticSize = Enum.AutomaticSize.X
    content.Parent = bar
    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Horizontal
    list.VerticalAlignment = Enum.VerticalAlignment.Center
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = content
    local line = Instance.new("Frame")
    line.BorderSizePixel = 0
    line.BackgroundColor3 = T["Accent"]
    line.Size = UDim2.new(1, -10, 0, 1)
    line.Position = UDim2.new(0, 5, 0, 0)
    line.ZIndex = 3
    line.Parent = bar
    local lg = Instance.new("UIGradient")
    lg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
    lg.Parent = line

    local function iconImage(parent, name, size)
        local img = Instance.new("ImageLabel")
        img.BackgroundTransparency = 1
        img.Size = UDim2.new(0, size, 0, size)
        img.ImageColor3 = T["Text"]
        img.Parent = parent
        local function apply(n)
            local i = ZR_Red.GetIcon and ZR_Red:GetIcon(n)
            if i then
                img.Image = i.Url or ("rbxassetid://" .. tostring(i.Id))
                img.ImageRectOffset = i.ImageRectOffset or Vector2.zero
                img.ImageRectSize = i.ImageRectSize or Vector2.zero
            end
        end
        apply(name)
        return img, apply
    end

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.AutoButtonColor = false
    toggleBtn.BackgroundTransparency = 1
    toggleBtn.Text = ""
    toggleBtn.Size = UDim2.new(0, 0, 1, 0)
    toggleBtn.AutomaticSize = Enum.AutomaticSize.X
    toggleBtn.LayoutOrder = 1
    toggleBtn.Parent = content
    local tl = Instance.new("UIListLayout")
    tl.FillDirection = Enum.FillDirection.Horizontal
    tl.VerticalAlignment = Enum.VerticalAlignment.Center
    tl.Padding = UDim.new(0, 6)
    tl.SortOrder = Enum.SortOrder.LayoutOrder
    tl.Parent = toggleBtn
    local tp = Instance.new("UIPadding")
    tp.PaddingLeft = UDim.new(0, 10)
    tp.PaddingRight = UDim.new(0, 10)
    tp.Parent = toggleBtn
    local menuIcon = iconImage(toggleBtn, "menu", 15)
    menuIcon.LayoutOrder = 1
    local toggleText = Instance.new("TextLabel")
    toggleText.BackgroundTransparency = 1
    toggleText.FontFace = face
    toggleText.TextSize = 13
    toggleText.Text = "Toggle"
    toggleText.TextColor3 = T["Text"]
    toggleText.AutomaticSize = Enum.AutomaticSize.X
    toggleText.Size = UDim2.new(0, 0, 1, 0)
    toggleText.LayoutOrder = 2
    toggleText.Parent = toggleBtn

    local div = Instance.new("Frame")
    div.BorderSizePixel = 0
    div.BackgroundColor3 = T["Outline"]
    div.Size = UDim2.new(0, 1, 0, 18)
    div.LayoutOrder = 2
    div.Parent = content

    local lockBtn = Instance.new("TextButton")
    lockBtn.AutoButtonColor = false
    lockBtn.BackgroundTransparency = 1
    lockBtn.Text = ""
    lockBtn.Size = UDim2.new(0, 34, 1, 0)
    lockBtn.LayoutOrder = 3
    lockBtn.Parent = content
    local lockIcon, setLockIcon = iconImage(lockBtn, "lock-open", 15)
    lockIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    lockIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

    local function tween(o, props) TS:Create(o, TweenInfo.new(0.2), props):Play() end
    local function refresh()
        local open = ZR_RedWin and ZR_RedWin.IsOpen
        local accent = ZR_Red.Theme["Accent"]
        local text = ZR_Red.Theme["Text"]
        tween(menuIcon, { ImageColor3 = open and accent or text })
        tween(toggleText, { TextColor3 = open and accent or text })
        tween(lockIcon, { ImageColor3 = ZR_Red.DragLocked and accent or text })
        tween(outline, { Color = ZR_Red.DragLocked and accent or ZR_Red.Theme["Outline"] })
        setLockIcon(ZR_Red.DragLocked and "lock" or "lock-open")
    end

    local dragging, moved, startPos, startInput
    toggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            startPos, startInput = bar.Position, input.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if not dragging or ZR_Red.DragLocked then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - startInput
            if d.Magnitude > 8 then moved = true end
            if moved then
                bar.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            if not moved then
                Library:Toggle()
                task.delay(0.05, refresh)
            end
        end
    end)
    lockBtn.MouseButton1Click:Connect(function()
        ZR_Red.DragLocked = not ZR_Red.DragLocked
        refresh()
        Library:Notify({ Title = "ZRHUB", Description = ZR_Red.DragLocked and "Menu locked in place." or "Menu unlocked.", Time = 2 })
    end)

    task.spawn(function()
        while gui.Parent and not Library.Unloaded do
            task.wait(0.4)
            bar.BackgroundColor3 = ZR_Red.Theme["Inline"]
            div.BackgroundColor3 = ZR_Red.Theme["Outline"]
            line.BackgroundColor3 = ZR_Red.Theme["Accent"]
            refresh()
        end
    end)
    refresh()
    Library:OnUnload(function() pcall(function() gui:Destroy() end) end)
end

-- settings page extras + credits page (called at the very end)
function ZR_Finish()
    pcall(function() ZR_RedWin:Init() end)
    local credits = ZR_section(ZR_RedWin:Page({ Name = "credits", Icon = "info" }), "Credits", 1)
    credits:AddLabel("Made by tung zo1os")
    credits:AddButton({
        Text = "Copy Discord Link",
        Func = function()
            pcall(setclipboard, "https://discord.gg/TCuMcKy9j4")
            Library:Notify({ Title = "Copied!", Description = "Discord link copied.", Time = 3 })
        end,
    })
    ZR_AddOpenButton()
end

-- Obsidian add-ons are replaced by the red UI's own settings page
local function ZR_stub()
    return setmetatable({}, { __index = function() return function() end end })
end
ThemeManager = ZR_stub()
SaveManager = ZR_stub()
pcall(function()
    getgenv().ThemeManager = ThemeManager
    getgenv().SaveManager = SaveManager
end)
end


local Library = getgenv().Library
if Library then
    if not Library.SetDPIScale then function Library:SetDPIScale() end end
    if not Library.SetWatermark then function Library:SetWatermark() end end
    if not Library.SetWatermarkVisibility then function Library:SetWatermarkVisibility() end end
end


-- ===================== ZRHUB DOORS (red facade) =====================

local LoadStart = tick()

if shared.RushHubLoaded then
    return
end
shared.RushHubLoaded = true

getgenv().RushHub = {
    Legit = true
}

-- ════════════════════════════════════════════════════════════════
-- ENVIRONMENT (inlined)
-- ════════════════════════════════════════════════════════════════
local Environment = {}
local Log = {}
local Tested = 0
local Failed = 0
local Passed = 0

local BrokenFeatures = {
    ["Volcano"] = {"run_on_actor", "oth"},
    ["Opiumware"] = {"gethiddenproperty"},
    ["Solara"] = {"require"},
    ["Xeno"] = {"require"},
}

local RootEnv = getfenv(0)

local function GetGlobal(Path)
    local Value = RootEnv
    while Value ~= nil and Path ~= "" do
        local Name, NextPath = string.match(Path, "^([^.]+)%.?(.*)$")
        Value = Value[Name]
        Path = NextPath
    end
    return Value
end

local Global = setmetatable({}, {
    __index = function(Self, Name)
        return GetGlobal(Name)
    end,
})

local EnvServices = setmetatable({}, {
    __index = function(Self, Name)
        return game:GetService(Name)
    end,
})

local Results = {}

local function AddResult(Name, Text, DidPass)
    table.insert(Results, Text)
    Log[Name] = { Passed = DidPass, Reason = Text }
end

Environment.Results = Results
Environment.PrintResults = function()
    local Executor = Environment.identifyexecutor and Environment.identifyexecutor() or "Unknown"
    print("Test Result")
    for _, Result in ipairs(Results) do
        print(Result)
        task.wait()
    end
    print("Executor - " .. Executor)
    print("Tests Passed: " .. Passed .. "/" .. Tested)
    print("Test Score: " .. math.floor((Passed / Tested) * 100 + 0.5) .. "%")
end

local function RunTest(Name, Test, InternalName)
    local TimedOut = false
    Tested = Tested + 1

    local ExecutorName = Global.identifyexecutor and Global.identifyexecutor() or "Unknown"
    local BrokenList = BrokenFeatures[ExecutorName]
    if BrokenList and table.find(BrokenList, Name) then
        AddResult(Name, "❌ " .. Name .. " failed: test has been skipped", false)
        Failed = Failed + 1
        return
    end

    local TargetGlobal = Global[Name]
    if not TargetGlobal then
        AddResult(Name, "❌ " .. Name .. " failed: function is nil", false)
        Failed = Failed + 1
        return
    end

    local Time = 0
    local Finished = false

    task.spawn(function()
        local Success, Result = pcall(Test)
        if not TimedOut then
            if Success then
                local Key = InternalName or Name
                Environment[Key] = TargetGlobal
                AddResult(Name, "✅ " .. Name, true)
                Passed = Passed + 1
            else
                AddResult(Name, "❌ " .. Name .. " failed: " .. tostring(Result), false)
                Failed = Failed + 1
            end
        end
        Finished = true
    end)

    while not Finished do
        Time = Time + 1
        if Time > 100 then
            AddResult(Name, "❌ " .. Name .. " failed: test timed out", false)
            Failed = Failed + 1
            TimedOut = true
            break
        end
        task.wait(0.1)
    end
end

RunTest("getgenv", function()
    assert(typeof(Global.getgenv()) == "table", "Did not return a table")
    Global.getgenv().Example = "Test"
    assert(Example == "Test", "Failed to set a global variable")
    Global.getgenv().Example = nil
end)

RunTest("getrenv", function()
    assert(Environment.getgenv, "getgenv is required to test")
    local Env = Global.getrenv()
    assert(typeof(Env) == "table", "Did not return a table")
    assert(typeof(Env.print) == "function", "Did not return an environment table")
    assert(Global.getrenv ~= Global.getgenv, "getrenv is an alias of getgenv")
    assert(Global.getgenv() ~= Global.getrenv(), "Returned executor environment")
    local Success = pcall(function()
        return Env.loadstring([[return 10]])()
    end)
    assert(Success == false, "Should error when calling loadstring from roblox environment")
end)

RunTest("getgc", function()
    local TestFunction = function() return 10 end
    local TestTable = { Value = 10 }
    local YesTables = Global.getgc(true)
    local NoTables = Global.getgc(false)
    assert(table.find(YesTables, TestTable), "Failed to find a table")
    assert(table.find(YesTables, TestFunction), "Failed to find a function")
    assert(not table.find(NoTables, TestTable), "Should not return a table when called with false")
    assert(table.find(NoTables, TestFunction), "Failed to find a function")
end)

RunTest("identifyexecutor", function()
    assert(typeof(Global.identifyexecutor()) == "string", "Did not return a string")
end)

RunTest("request", function()
    local Response = Global.request({
        Url = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua",
        Method = "GET",
    })
    assert(Response.StatusCode == 200, "Status code should be 200")
    assert(typeof(Response.Body) == "string", "Body should be a string")
end)

RunTest("cloneref", function()
    local TestPart = Instance.new("Part")
    local Clone = Global.cloneref(TestPart)
    assert(typeof(Clone) == "Instance", "Should return an Instance")
    assert(TestPart ~= Clone, "Clone should not be equal to original")
    TestPart.Name = "Test"
    assert(Clone.Name == "Test", "Changing the original did not change the clone")
    TestPart:Destroy()
end)

RunTest("gethui", function()
    local Hui = Global.gethui()
    assert(typeof(Hui) == "Instance", "Should return an instance")
    local ValidClasses = { "ScreenGui", "Folder", "BasePlayerGui", "CoreGui" }
    if not Hui:IsDescendantOf(EnvServices.CoreGui) and Hui.ClassName ~= "CoreGui" or not table.find(ValidClasses, Hui.ClassName) then
        error("Did not return a valid gui container")
    end
end)

RunTest("getcallbackvalue", function()
    local TestBindable = Instance.new("BindableFunction")
    TestBindable.OnInvoke = function(Value) return Value * 10 end
    local Callback = Global.getcallbackvalue(TestBindable, "OnInvoke")
    local Success, Result = pcall(function()
        assert(typeof(Callback) == "function", "Did not return a function")
        assert(Callback(5) == 50, "Did not return the callback value")
    end)
    TestBindable:Destroy()
    assert(Success, Result)
end)

RunTest("getinstances", function()
    local TestPart1 = Instance.new("Part")
    local TestPart2 = Instance.new("Part", EnvServices.Workspace)
    local InstanceList = Global.getinstances()
    local Found1 = table.find(InstanceList, TestPart1)
    local Found2 = table.find(InstanceList, TestPart2)
    TestPart1:Destroy()
    TestPart2:Destroy()
    assert(Found2, "Did not return an instance")
    assert(Found1, "Did not return an instance parented to nil")
end)

RunTest("getnilinstances", function()
    local TestPart1 = Instance.new("Part")
    local TestPart2 = Instance.new("Part", EnvServices.Workspace)
    local InstanceList = Global.getnilinstances()
    local FoundNil = table.find(InstanceList, TestPart1)
    local FoundParented = table.find(InstanceList, TestPart2)
    TestPart1:Destroy()
    TestPart2:Destroy()
    assert(not FoundParented, "Returned an instance not parented to nil")
    assert(FoundNil, "Did not return an instance parented to nil")
end)

RunTest("fireproximityprompt", function()
    local TestPart = Instance.new("Part", EnvServices.Workspace)
    local TestPrompt = Instance.new("ProximityPrompt", TestPart)
    local Fired = false
    local Connection = TestPrompt.Triggered:Connect(function() Fired = true end)
    Global.fireproximityprompt(TestPrompt)
    local Tries = 0
    while not Fired and Tries < 10 do Tries = Tries + 1 task.wait(0.1) end
    Connection:Disconnect()
    TestPart:Destroy()
    assert(Fired == true, "Failed to fire a proximity prompt")
end)

RunTest("fireclickdetector", function()
    local TestPart = Instance.new("Part", EnvServices.Workspace)
    local TestClick = Instance.new("ClickDetector", TestPart)
    local Fired = false
    local Connection = TestClick.MouseClick:Connect(function() Fired = true end)
    Global.fireclickdetector(TestClick)
    local Tries = 0
    while not Fired and Tries < 10 do Tries = Tries + 1 task.wait(0.1) end
    Connection:Disconnect()
    TestPart:Destroy()
    assert(Fired == true, "Failed to fire a click detector")
end)

RunTest("firetouchinterest", function()
    local TestPart1 = Instance.new("Part", EnvServices.Workspace)
    TestPart1.Position = Vector3.new(0, 1000, 0)
    local TestPart2 = Instance.new("Part", EnvServices.Workspace)
    TestPart2.Position = Vector3.new(0, 1000, 0)
    local Fired = false
    local Connection = TestPart1.Touched:Connect(function(Child)
        if Child == TestPart2 then Fired = true end
    end)
    Global.firetouchinterest(TestPart1, TestPart2, 0)
    task.wait()
    Global.firetouchinterest(TestPart1, TestPart2, 1)
    local Tries = 0
    while not Fired and Tries < 10 do Tries = Tries + 1 task.wait(0.1) end
    Connection:Disconnect()
    TestPart1:Destroy()
    TestPart2:Destroy()
    assert(Fired == true, "Failed to fire a touch interest")
end)

RunTest("clonefunction", function()
    local TestFunction = function() return 10 end
    local TestClone = Global.clonefunction(TestFunction)
    assert(TestFunction ~= TestClone, "Returned the original function")
    assert(TestFunction() == TestClone(), "Clone did not return the same as the original")
end)

RunTest("newcclosure", function()
    local TestFunction = function() return 10 end
    local TestC = Global.newcclosure(TestFunction)
    assert(TestFunction ~= TestC, "Returned the original function")
    assert(TestFunction() == TestC(), "Did not return the same value as the original")
    assert(TestC() == 10, "Did not return the correct value")
    assert(debug.info(TestC, "s") == "[C]", "Did not return a C function")
end)

RunTest("hookfunction", function()
    local TestFunction = function() return 10 end
    local TestC = Global.newcclosure(function() return 25 end)
    local TestHook = function() return 100 end
    local Old = Global.hookfunction(TestFunction, TestHook)
    local OldC = Global.hookfunction(TestC, TestHook)
    assert(TestFunction ~= TestHook, "Original and hook are the same function")
    assert(debug.info(TestC, "s") == "[C]", "Hooked C function is no longer in C")
    assert(TestFunction() == 100, "Did not change the return value")
    assert(Old() == 10, "Did not return the original function")
    assert(OldC() == 25, "Did not return the original C function")
end)

RunTest("restorefunction", function()
    assert(Environment.hookfunction, "hookfunction is required to test")
    local TestFunction = function() return 10 end
    local TestHook = function() return 100 end
    Global.hookfunction(TestFunction, TestHook)
    Global.restorefunction(TestFunction)
    assert(TestFunction() == 10, "Failed to unhook a function")
end)

RunTest("isfunctionhooked", function()
    assert(Environment.hookfunction, "hookfunction is required to test")
    assert(Environment.restorefunction, "restorefunction is required to test")
    local TestFunction = function() return 10 end
    local TestHook = function() return 100 end
    Global.hookfunction(TestFunction, TestHook)
    assert(Global.isfunctionhooked(TestFunction) == true, "Did not return true for a hooked function")
    Global.restorefunction(TestFunction)
    assert(Global.isfunctionhooked(TestFunction) == false, "Did not return false for an unhooked function")
end)

RunTest("isexecutorclosure", function()
    assert(Environment.newcclosure, "newcclosure is required to test")
    local TestFunction = function() return 10 end
    local TestC = Global.newcclosure(TestFunction)
    assert(Global.isexecutorclosure(TestFunction) == true, "Did not return true for an executor function")
    assert(Global.isexecutorclosure(Global.newcclosure) == true, "Did not return true for an executor global")
    assert(Global.isexecutorclosure(warn) == false, "Did not return false for a Roblox global")
    assert(Global.isexecutorclosure(TestC) == true, "Did not return true for an executor C function")
end)

RunTest("getnamecallmethod", function()
    pcall(function() game:ExampleNamecall() end)
    assert(typeof(Global.getnamecallmethod()) == "string", "Did not return a string")
    assert(Global.getnamecallmethod() == "ExampleNamecall", "Did not return the correct method")
end)

RunTest("hookmetamethod", function()
    assert(Environment.getnamecallmethod, "getnamecallmethod is required to test")
    assert(Environment.newcclosure, "newcclosure is required to test")
    local TestTable = setmetatable({}, {
        __index = Global.newcclosure(function() return "normal" end),
    })
    Global.hookmetamethod(TestTable, "__index", Global.newcclosure(function() return "hooked" end))
    assert(TestTable.Example == "hooked", "Failed to hook a metamethod")
end)

RunTest("getrawmetatable", function()
    local TestTable = { __metatable = "Locked!" }
    local TestObject = setmetatable({}, TestTable)
    assert(Global.getrawmetatable(TestObject) == TestTable, "Did not return the metatable")
end)

RunTest("setrawmetatable", function()
    assert(Environment.getrawmetatable, "getrawmetatable is required to test")
    local TestTable = { __metatable = "Locked!" }
    local TestObject = setmetatable({}, TestTable)
    Global.setrawmetatable(TestObject, { __index = function() return "Edited!" end })
    assert(TestObject.Example == "Edited!", "Failed to set the metatable")
end)

RunTest("isreadonly", function()
    local TestTable = {}
    local FrozenTable = table.freeze({})
    assert(Global.isreadonly(TestTable) == false, "Did not return false for a writeable table")
    assert(Global.isreadonly(FrozenTable) == true, "Did not return true for a readonly table")
end)

RunTest("setreadonly", function()
    assert(Environment.isreadonly, "isreadonly is required to test")
    local TestTable = { Value = 10 }
    table.freeze(TestTable)
    Global.setreadonly(TestTable, false)
    TestTable.Value = 100
    assert(Global.isreadonly(TestTable) == false, "Failed to set readonly")
end)

RunTest("Drawing.new", function()
    assert(typeof(Global.Drawing.new) == "function", "Drawing.new is not a function")
    local NewShape = Global.Drawing.new("Circle")
    NewShape.Visible = false
    NewShape.Radius = 10
    NewShape.Thickness = 1
    NewShape.Filled = false
    NewShape.NumSides = 10
    NewShape:Remove()
end, "Drawing_New")

RunTest("Drawing.Fonts", function()
    assert(typeof(Global.Drawing.Fonts) == "table", "Drawing.Fonts is not a table")
end, "Drawing_Fonts")

RunTest("writefile", function()
    Global.writefile("RushHub_Test_File", "example")
    assert(Global.isfile("RushHub_Test_File") == true, "Failed to create a file")
    assert(Global.readfile("RushHub_Test_File") == "example", "File does not contain expected data")
end)

RunTest("isfile", function()
    assert(Global.isfile("RushHub_Test_File") == true, "Did not return true for a valid file")
end)

RunTest("readfile", function()
    assert(Global.readfile("RushHub_Test_File") == "example", "Did not return the expected data")
end)

RunTest("appendfile", function()
    Global.appendfile("RushHub_Test_File", "_appended")
    assert(Global.readfile("RushHub_Test_File") == "example_appended", "Failed to append content to a file")
end)

RunTest("loadfile", function()
    Global.writefile("RushHub_Test_Load", [[return 25]])
    assert(Global.loadfile("RushHub_Test_Load")() == 25, "Failed to load and execute a file")
end)

RunTest("delfile", function()
    Global.delfile("RushHub_Test_File")
    Global.delfile("RushHub_Test_Load")
    assert(Global.isfile("RushHub_Test_File") == false, "Failed to delete a file")
end)

RunTest("makefolder", function()
    Global.makefolder("RushHub_Test_Folder")
    assert(Global.isfolder("RushHub_Test_Folder") == true, "Failed to create a folder")
end)

RunTest("delfolder", function()
    Global.delfolder("RushHub_Test_Folder")
    assert(Global.isfolder("RushHub_Test_Folder") == false, "Failed to delete a folder")
end)

RunTest("listfiles", function()
    Global.makefolder("RushHub_ListFiles_Test")
    Global.writefile("RushHub_ListFiles_Test/Test1", "test 1")
    Global.writefile("RushHub_ListFiles_Test/Test2", "test 2")
    local FilesList = Global.listfiles("RushHub_ListFiles_Test")
    local Found1, Found2 = false, false
    assert(#FilesList == 2, "Did not return the correct number of files")
    for _, File in ipairs(FilesList) do
        local Content = Global.readfile(File)
        if Content == "test 1" then Found1 = true
        elseif Content == "test 2" then Found2 = true end
    end
    Global.delfolder("RushHub_ListFiles_Test")
    assert(Found1 == true, "Did not return the first file")
    assert(Found2 == true, "Did not return the second file")
end)

RunTest("getcustomasset", function()
    assert(Environment.writefile, "writefile is required to test")
    local Content = game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua")
    Global.writefile("RushHub_Test_Image", Content)
    local Asset = Global.getcustomasset("RushHub_Test_Image")
    local TestImage = Instance.new("ImageLabel", EnvServices.CoreGui.RobloxGui)
    TestImage.Image = Asset
    local Tries = 0
    while not TestImage.IsLoaded and Tries < 10 do Tries = Tries + 1 task.wait(0.1) end
    local IsLoaded = TestImage.IsLoaded
    TestImage:Destroy()
    Global.delfile("RushHub_Test_Image")
    assert(string.find(Asset, "rbxasset://"), "Should return an rbxasset id")
    assert(IsLoaded == true, "Failed to load a PNG image")
end)

RunTest("gethiddenproperty", function()
    local TestPart = Instance.new("Part")
    local Value = Global.gethiddenproperty(TestPart, "NetworkIsSleeping")
    TestPart:Destroy()
    assert(Value == false, "Did not return the correct property value")
end)

RunTest("sethiddenproperty", function()
    assert(Environment.gethiddenproperty, "gethiddenproperty is required to test")
    local TestPart = Instance.new("Part")
    Global.sethiddenproperty(TestPart, "NetworkIsSleeping", true)
    local Value = Global.gethiddenproperty(TestPart, "NetworkIsSleeping")
    TestPart:Destroy()
    assert(Value == true, "Failed to set a hidden property")
end)

RunTest("getthreadidentity", function()
    local Identity = Global.getthreadidentity()
    assert(typeof(Identity) == "number", "Did not return a number")
    assert(Identity > 0, "Returned an invalid identity")
    assert(Identity < 9, "Returned an invalid identity")
end)

RunTest("setthreadidentity", function()
    assert(Environment.getthreadidentity, "getthreadidentity is needed to test")
    local Old = Global.getthreadidentity()
    Global.setthreadidentity(2)
    assert(EnvServices.CoreGui == nil, "Capabilities do not match set identity")
    Global.setthreadidentity(Old)
end)

RunTest("isnetworkowner", function()
    local Test = Instance.new("Part", EnvServices.Workspace)
    local RootPart = EnvServices.Players.LocalPlayer.Character.HumanoidRootPart
    local TestPart
    for _, Part in ipairs(EnvServices.Workspace:GetDescendants()) do
        if Part:IsA("BasePart") and Part.Anchored then TestPart = Part break end
    end
    RootPart.Anchored = true
    local IsOwned = Global.isnetworkowner(RootPart)
    RootPart.Anchored = false
    local IsClientOwned = Global.isnetworkowner(Test)
    local IsNotOwned = TestPart and Global.isnetworkowner(TestPart)
    Test:Destroy()
    assert(TestPart ~= nil, "Skipped, no anchored part to test with")
    assert(IsClientOwned == true, "Did not return true for a client owned part")
    assert(IsNotOwned == false, "Did not return false for a non client owned part")
    assert(IsOwned == true, "Did not return true for a client owned anchored part")
end)

RunTest("firesignal", function()
    local TestEvent = Instance.new("RemoteEvent")
    local Fired = false
    local Value1, Value2, Value3
    local Connection = TestEvent.OnClientEvent:Connect(function(Arg1, Arg2, Arg3)
        Fired = true Value1 = Arg1 Value2 = Arg2 Value3 = Arg3
    end)
    Global.firesignal(TestEvent.OnClientEvent, "Example", 10, true)
    local Tries = 0
    while not Fired and Tries < 10 do Tries = Tries + 1 task.wait(0.1) end
    Connection:Disconnect()
    TestEvent:Destroy()
    assert(Fired == true, "Failed to fire a signal")
    assert(Value1 == "Example", "Fired signal with incorrect data")
    assert(Value2 == 10, "Fired signal with incorrect data")
    assert(Value3 == true, "Fired signal with incorrect data")
end)

RunTest("replicatesignal", function()
    local TestButton = Instance.new("Frame")
    Global.replicatesignal(TestButton.MouseWheelForward, 69, 420)
    local Success = pcall(function()
        Global.replicatesignal(TestButton.MouseWheelForward)
        Global.replicatesignal(TestButton.MouseWheelForward, 69)
    end)
    TestButton:Destroy()
    assert(Success == false, "Did not throw an error with invalid arguments")
end)

RunTest("getconnections", function()
    local Fired = false
    local Connection = game.ChildAdded:Connect(function(Child)
        if Child == "Example" then Fired = true end
    end)
    for _, Conn in ipairs(getconnections(game.ChildAdded)) do
        Conn:Fire("Example")
    end
    local Tries = 0
    while not Fired and Tries < 10 do Tries = Tries + 1 task.wait(0.1) end
    Connection:Disconnect()
    assert(Fired == true, "Failed to fire a connection's signals")
end)

RunTest("require", function()
    local TestScript = Global.require(EnvServices.Players.LocalPlayer.PlayerScripts.PlayerModule)
    assert(typeof(TestScript) == "table", "Did not return a table")
    assert(typeof(TestScript.GetControls) == "function", "Did not return the expected data")
    local Original = TestScript.GetControls
    TestScript.GetControls = function() return "test" end
    assert(TestScript.GetControls() == "test", "Unable to change module values")
    TestScript.GetControls = Original
    TestScript = nil
end)

getgenv().RushHub.Environment = Environment

-- ════════════════════════════════════════════════════════════════
-- ESP LIBRARY (inlined) — FPS FIX APPLIED
-- Single centralized render loop replaces per-object Heartbeat connections
-- Highlight instances pooled (toggle Enabled instead of destroy/create)
-- ════════════════════════════════════════════════════════════════
local ESPLibrary = {
    Font = Enum.Font.RobotoCondensed,
    Rainbow = false,
    Tracers = false,
    Unloaded = false,
    ShowDistance = false,
    MatchColors = true,
    Arrows = false,
    TextTransparency = 0,
    TracerOrigin = "Bottom",
    FillTransparency = 0.75,
    OutlineTransparency = 0,
    TextOutlineTransparency = 0,
    FadeTime = 0,
    RenderLimit = 240,
    TracerSize = 0.5,
    ArrowRadius = 200,
    TextSize = 20,
    DistanceSizeRatio = 1,
    OutlineColor = Color3.fromRGB(255, 255, 255),
    RainbowColor = Color3.fromRGB(255, 255, 255),
    ElementsEnabled = {},
    TransparencyEnabled = {},
    Highlights = {},
    Labels = {},
    Frames = {},
    Lines = {},
    ArrowsTable = {},
    ColorTable = {},
    TextTable = {},
    ConnectionsTable = {},
    Objects = {},
    TotalObjects = {},
    -- FPS FIX: centralized render loop fields
    RenderConnection = nil,
    RenderAccumulator = 0,
}

local RainbowState = { HueSetup = 0, Hue = 0, Step = 0, Color = Color3.new() }

local ESPCloneRef = cloneref or function(O) return O end
local ESPPlayers = ESPCloneRef(game:GetService("Players"))
local ESPCoreGui = getgenv and ESPCloneRef(game:GetService("CoreGui")) or ESPPlayers.LocalPlayer.PlayerGui
local ESPWorkspace = ESPCloneRef(workspace)
local ESPRunService = ESPCloneRef(game:GetService("RunService"))
local ESPTweenService = ESPCloneRef(game:GetService("TweenService"))
local ESPUserInputService = ESPCloneRef(game:GetService("UserInputService"))
local ESPDebris = ESPCloneRef(game:GetService("Debris"))
local ESPLocalPlayer = ESPPlayers.LocalPlayer

local function GetHiddenUI()
    if gethui then return gethui() end
    local Folder = Instance.new("Folder", ESPCoreGui)
    Folder.Name = ("%032x"):format(math.random(0, 2^31))
    return Folder
end

function ESPLibrary:GenerateRandomString()
    local Chars = {}
    local Pool = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local PoolLen = #Pool
    for I = 1, 24 do
        Chars[I] = Pool:sub(math.random(1, PoolLen), math.random(1, PoolLen))
    end
    return table.concat(Chars)
end

local ESPHiddenUI = GetHiddenUI()
local ESPCamera = ESPWorkspace.CurrentCamera

local ESPScreenGui = Instance.new("ScreenGui")
ESPScreenGui.ResetOnSpawn = false
ESPScreenGui.IgnoreGuiInset = true
ESPScreenGui.Name = ESPLibrary:GenerateRandomString()
ESPScreenGui.Parent = ESPHiddenUI

local ESPHighlightsFolder = Instance.new("Folder")
ESPHighlightsFolder.Name = ESPLibrary:GenerateRandomString()
ESPHighlightsFolder.Parent = ESPScreenGui

local ESPBillboardsFolder = Instance.new("Folder")
ESPBillboardsFolder.Name = ESPLibrary:GenerateRandomString()
ESPBillboardsFolder.Parent = ESPScreenGui

local ESPTracersFrame = Instance.new("Frame")
ESPTracersFrame.Size = UDim2.new(1, 0, 1, 0)
ESPTracersFrame.BackgroundTransparency = 1
ESPTracersFrame.Visible = false
ESPTracersFrame.Name = ESPLibrary:GenerateRandomString()
ESPTracersFrame.Parent = ESPScreenGui

local ESPArrowsFrame = Instance.new("Frame")
ESPArrowsFrame.Size = UDim2.new(1, 0, 1, 0)
ESPArrowsFrame.BackgroundTransparency = 1
ESPArrowsFrame.Visible = false
ESPArrowsFrame.Name = ESPLibrary:GenerateRandomString()
ESPArrowsFrame.Parent = ESPScreenGui

local ArrowTemplate = Instance.new("ImageLabel")
ArrowTemplate.Image = "rbxassetid://16368985219"
ArrowTemplate.Size = UDim2.new(0, 50, 0, 50)
ArrowTemplate.AnchorPoint = Vector2.new(0.5, 0.5)
ArrowTemplate.BackgroundTransparency = 1
ArrowTemplate.ImageTransparency = 1
local ArrowConstraint = Instance.new("UIAspectRatioConstraint")
ArrowConstraint.AspectRatio = 1
ArrowConstraint.Name = ESPLibrary:GenerateRandomString()
ArrowConstraint.Parent = ArrowTemplate

local function ESPMakeTween(Instance_, Props)
    local Info = TweenInfo.new(ESPLibrary.FadeTime, Enum.EasingStyle.Quad)
    return ESPTweenService:Create(Instance_, Info, Props)
end

local function ESPPlayTween(Instance_, Props)
    ESPMakeTween(Instance_, Props):Play()
end

local function DestroyObjectData(Object)
    local Highlight = ESPLibrary.Highlights[Object]
    if Highlight then Highlight:Destroy() ESPLibrary.Highlights[Object] = nil end
    local Frame = ESPLibrary.Frames[Object]
    if Frame then Frame:Destroy() ESPLibrary.Frames[Object] = nil end
    local LineData = ESPLibrary.Lines[Object]
    if LineData then if LineData[1] then LineData[1]:Destroy() end ESPLibrary.Lines[Object] = nil end
    local Arrow = ESPLibrary.ArrowsTable[Object]
    if Arrow then Arrow:Destroy() ESPLibrary.ArrowsTable[Object] = nil end
    local Conns = ESPLibrary.ConnectionsTable[Object]
    if Conns then for _, Conn in ipairs(Conns) do Conn:Disconnect() end ESPLibrary.ConnectionsTable[Object] = nil end
    ESPLibrary.Labels[Object] = nil
    ESPLibrary.ColorTable[Object] = nil
    ESPLibrary.TextTable[Object] = nil
    ESPLibrary.ElementsEnabled[Object] = nil
    ESPLibrary.TransparencyEnabled[Object] = nil
    ESPLibrary.Objects[Object] = nil
    for Idx = #ESPLibrary.TotalObjects, 1, -1 do
        if ESPLibrary.TotalObjects[Idx] == Object then table.remove(ESPLibrary.TotalObjects, Idx) break end
    end
end

-- ════════════════════════════════════════════════════════════════
-- FPS FIX: Centralized render function for a single object
-- Replaces the per-object Heartbeat connection approach
-- ════════════════════════════════════════════════════════════════
function ESPLibrary:RenderObject(Object)
    if self.ElementsEnabled[Object] ~= true then return end
    if not Object or not Object.Parent or not Object:IsDescendantOf(game) then
        self:RemoveESP(Object)
        return
    end

    local ObjectPos = Object:GetPivot().Position
    local ScreenPoint, OnScreen = ESPCamera:WorldToViewportPoint(ObjectPos)
    local Frame = self.Frames[Object]
    local Label = self.Labels[Object]
    local CachedHighlight = self.Highlights[Object]
    local LineData = self.Lines[Object]

    -- FPS FIX: Toggle Highlight.Enabled instead of destroy/create
    if not OnScreen then
        if CachedHighlight then CachedHighlight.Enabled = false end
        if Frame then Frame.Visible = false end
        if LineData and LineData[1] then LineData[1].Visible = false end
    else
        if self.ElementsEnabled[Object] == true then
            if not CachedHighlight or not CachedHighlight.Parent then
                if CachedHighlight then CachedHighlight:Destroy() end
                CachedHighlight = Instance.new("Highlight")
                CachedHighlight.FillTransparency = self.FillTransparency
                CachedHighlight.OutlineTransparency = self.OutlineTransparency
                CachedHighlight.Name = self:GenerateRandomString()
                CachedHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                CachedHighlight.Adornee = Object
                CachedHighlight.Parent = ESPHighlightsFolder
                self.Highlights[Object] = CachedHighlight
            end
            CachedHighlight.Enabled = true
        end

        if Frame then
            Frame.Visible = true
            Frame.Position = UDim2.new(0, ScreenPoint.X, 0, ScreenPoint.Y)
        end
    end

    local ActiveColor = self.Rainbow and RainbowState.Color or self.ColorTable[Object] or Color3.fromRGB(255, 255, 255)
    if Label then Label.TextColor3 = ActiveColor end

    if CachedHighlight and CachedHighlight.Enabled then
        local Distance = math.floor((ESPCamera.CFrame.Position - ObjectPos).Magnitude)
        local DistanceText = self.ShowDistance and ("\n" .. '<font size="' .. math.round(self.TextSize * self.DistanceSizeRatio) .. '">[' .. Distance .. ']</font>') or ""
        if Label then Label.Text = self.TextTable[Object] .. DistanceText end
        CachedHighlight.FillColor = ActiveColor
        CachedHighlight.OutlineColor = self.MatchColors and ActiveColor or self.OutlineColor
        if self.TransparencyEnabled[Object] == true then
            CachedHighlight.FillTransparency = self.FillTransparency
            CachedHighlight.OutlineTransparency = self.OutlineTransparency
            if Label then
                Label.TextTransparency = self.TextTransparency
                Label.TextStrokeTransparency = self.TextOutlineTransparency
            end
        end
    end

    -- Tracers
    if LineData and CachedHighlight and self.Tracers == true and OnScreen then
        local ScreenSize = ESPCamera.ViewportSize
        local Origin
        if self.TracerOrigin == "Center" then Origin = Vector2.new(ScreenSize.X / 2, ScreenSize.Y / 2)
        elseif self.TracerOrigin == "Top" then Origin = Vector2.new(ScreenSize.X / 2, 0)
        elseif self.TracerOrigin == "Mouse" then
            local MouseLoc = ESPUserInputService:GetMouseLocation()
            Origin = Vector2.new(ESPLocalPlayer:GetMouse().X, MouseLoc.Y)
        else Origin = Vector2.new(ScreenSize.X / 2, ScreenSize.Y) end
        local Destination = Vector2.new(ScreenPoint.X, ScreenPoint.Y)
        local MidPoint = (Origin + Destination) / 2
        local Rotation = math.deg(math.atan2(Destination.Y - Origin.Y, Destination.X - Origin.X))
        local Length = (Origin - Destination).Magnitude
        LineData[1].Position = UDim2.new(0, MidPoint.X, 0, MidPoint.Y)
        LineData[1].Size = UDim2.new(0, Length, 0, 1)
        LineData[1].Rotation = Rotation
        LineData[1].BackgroundColor3 = ActiveColor
        LineData[1].BorderSizePixel = 0
        LineData[1].Visible = true
        LineData[2].Color = ActiveColor
        LineData[2].Thickness = self.TracerSize
    end

    -- Arrows (shown for off-screen, hidden for on-screen)
    if self.Arrows == true then
        local Arrow = self.ArrowsTable[Object]
        if Arrow == nil and self.ElementsEnabled[Object] == true then
            Arrow = ArrowTemplate:Clone()
            Arrow.Name = self:GenerateRandomString()
            Arrow:WaitForChild(ArrowConstraint.Name, 5)
            Arrow.Parent = ESPArrowsFrame
            self.ArrowsTable[Object] = Arrow
            ESPPlayTween(Arrow, { ImageTransparency = 0 })
        elseif Arrow and self.ElementsEnabled[Object] == true then
            if OnScreen and ScreenPoint.Z > 0 then
                Arrow.Visible = false
            else
                local ScreenSize = ESPCamera.ViewportSize
                local ScreenCenter = Vector2.new(ScreenSize.X / 2, ScreenSize.Y / 2)
                local ToObj = (ObjectPos - ESPCamera.CFrame.Position).Unit
                local Dir = Vector2.new(ScreenPoint.X, ScreenPoint.Y) - ScreenCenter
                if ESPCamera.CFrame.LookVector:Dot(ToObj) < 0 then Dir = -Dir end
                local Angle = math.atan2(Dir.Y, Dir.X)
                local Radius = math.min(ScreenSize.X, ScreenSize.Y) / 2 - (400 - self.ArrowRadius)
                local ArrowPos = ScreenCenter + Dir.Unit * Radius
                Arrow.Position = UDim2.new(0, ArrowPos.X, 0, ArrowPos.Y)
                Arrow.Rotation = math.deg(Angle) - 90
                Arrow.Visible = true
                Arrow.ImageColor3 = self.Rainbow and self.RainbowColor or self.ColorTable[Object]
            end
        end
    end
end

-- FPS FIX: Single centralized render loop for ALL ESP objects
function ESPLibrary:StartRenderLoop()
    if self.RenderConnection then return end
    self.RenderConnection = ESPRunService.Heartbeat:Connect(function(Delta)
        if self.Unloaded then return end
        self.RenderAccumulator = self.RenderAccumulator + Delta
        local MinInterval = 1 / self.RenderLimit
        if self.RenderAccumulator < MinInterval then return end
        self.RenderAccumulator = 0

        for _, Object in ipairs(self.TotalObjects) do
            if self.ElementsEnabled[Object] == true then
                self:RenderObject(Object)
            end
        end
    end)
end

function ESPLibrary:AddESP(Parameters)
    local Object = Parameters.Object
    if self.ElementsEnabled[Object] == true or self.Unloaded == true then return end
    if not Object:IsA("BasePart") and not Object:IsA("Model") then return end

    -- FPS FIX: Clean up any stale connections from previous AddESP calls
    if self.ConnectionsTable[Object] then
        for _, Conn in ipairs(self.ConnectionsTable[Object]) do
            pcall(function() Conn:Disconnect() end)
        end
        table.clear(self.ConnectionsTable[Object])
    else
        self.ConnectionsTable[Object] = {}
    end

    self.ElementsEnabled[Object] = true
    self.TransparencyEnabled[Object] = false

    if self.Highlights[Object] then self.Highlights[Object]:Destroy() self.Highlights[Object] = nil end

    local Highlight = Instance.new("Highlight")
    Highlight.FillTransparency = 1
    Highlight.OutlineTransparency = 1
    Highlight.Name = self:GenerateRandomString()
    Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    Highlight.Adornee = Object
    Highlight.Parent = ESPHighlightsFolder
    self.Highlights[Object] = Highlight

    local TextFrame = Instance.new("Frame")
    TextFrame.Visible = false
    TextFrame.Name = self:GenerateRandomString()
    TextFrame.Size = UDim2.fromScale(1, 1)
    TextFrame.BackgroundTransparency = 1
    TextFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    TextFrame.Parent = ESPBillboardsFolder

    local TextLabel = Instance.new("TextLabel")
    TextLabel.Name = self:GenerateRandomString()
    TextLabel.BackgroundTransparency = 1
    TextLabel.Text = Parameters.Text
    TextLabel.TextTransparency = 1
    TextLabel.TextStrokeTransparency = self.TextOutlineTransparency
    TextLabel.Size = UDim2.new(1, 0, 1, 0)
    TextLabel.Font = self.Font
    TextLabel.TextSize = self.TextSize
    TextLabel.RichText = true
    TextLabel.TextColor3 = Parameters.Color
    TextLabel.Parent = TextFrame

    self.Frames[Object] = TextFrame
    self.Labels[Object] = TextLabel
    self.ColorTable[Object] = Parameters.Color
    self.TextTable[Object] = Parameters.Text
    self.Objects[Object] = Object
    table.insert(self.TotalObjects, Object)

    ESPPlayTween(Highlight, { FillTransparency = self.FillTransparency })
    ESPPlayTween(Highlight, { OutlineTransparency = self.OutlineTransparency })

    local TextFadeIn = ESPMakeTween(TextLabel, { TextTransparency = self.TextTransparency })
    TextFadeIn.Completed:Once(function() self.TransparencyEnabled[Object] = true end)
    TextFadeIn:Play()
    ESPPlayTween(TextLabel, { TextStrokeTransparency = self.TextOutlineTransparency })

    local LineFrame = Instance.new("Frame")
    LineFrame.Size = UDim2.new(0, 0, 0, 0)
    LineFrame.BackgroundTransparency = 1
    LineFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    LineFrame.Name = self:GenerateRandomString()
    LineFrame.Parent = ESPTracersFrame

    local Stroke = Instance.new("UIStroke")
    Stroke.Thickness = self.TracerSize
    Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    Stroke.Transparency = 1
    Stroke.Name = self:GenerateRandomString()
    Stroke.Parent = LineFrame

    ESPPlayTween(LineFrame, { BackgroundTransparency = 0 })
    ESPPlayTween(Stroke, { Transparency = 0 })
    self.Lines[Object] = { LineFrame, Stroke }

    -- FPS FIX: No per-object Heartbeat connection. Centralized loop handles rendering.
    self:StartRenderLoop()
end

function ESPLibrary:RemoveESP(Object)
    if self.Unloaded == true or self.ElementsEnabled[Object] ~= true then return end
    self.ElementsEnabled[Object] = false
    self.TransparencyEnabled[Object] = false
    local Label = self.Labels[Object]
    if Label then ESPPlayTween(Label, { TextTransparency = 1 }) end
    local LineData = self.Lines[Object]
    if LineData then
        if LineData[1] then ESPPlayTween(LineData[1], { BackgroundTransparency = 1 }) end
        if LineData[2] then ESPPlayTween(LineData[2], { Transparency = 1 }) end
    end
    local Highlight = self.Highlights[Object]
    if Highlight then
        ESPPlayTween(Highlight, { FillTransparency = 1 })
        ESPPlayTween(Highlight, { OutlineTransparency = 1 })
    end
    local Arrow = self.ArrowsTable[Object]
    if Arrow then ESPPlayTween(Arrow, { ImageTransparency = 1 }) end
    local FadeTime = self.FadeTime
    task.delay(FadeTime + 0.05, function()
        if self.ElementsEnabled[Object] == false then
            DestroyObjectData(Object)
        else
            local ReHighlight = self.Highlights[Object]
            if ReHighlight then
                ESPPlayTween(ReHighlight, { FillTransparency = self.FillTransparency })
                ESPPlayTween(ReHighlight, { OutlineTransparency = self.OutlineTransparency })
            end
        end
    end)
end

function ESPLibrary:UpdateObjectText(Object, Text) if self.TextTable[Object] ~= nil then self.TextTable[Object] = Text end end
function ESPLibrary:UpdateObjectColor(Object, Color) self.ColorTable[Object] = Color if self.Labels[Object] and self.Rainbow ~= true then self.Labels[Object].TextColor3 = Color end end
function ESPLibrary:SetColorTable(Name, Color) self.ColorTable[Name] = Color end
function ESPLibrary:SetFadeTime(Number) self.FadeTime = Number end
function ESPLibrary:SetRenderLimit(Number) self.RenderLimit = Number end
function ESPLibrary:SetTextTransparency(Number) self.TextTransparency = Number for _, Label in pairs(self.Labels) do Label.TextTransparency = Number end end
function ESPLibrary:SetFillTransparency(Number) self.FillTransparency = Number for _, H in pairs(self.Highlights) do if H:IsA("Highlight") then H.FillTransparency = Number end end end
function ESPLibrary:SetOutlineTransparency(Number) self.OutlineTransparency = Number for _, H in pairs(self.Highlights) do if H:IsA("Highlight") then H.OutlineTransparency = Number end end end
function ESPLibrary:SetTextSize(Number) self.TextSize = Number for _, Label in pairs(self.Labels) do Label.TextSize = Number end end
function ESPLibrary:SetTextOutlineTransparency(Number) self.TextOutlineTransparency = Number for _, Label in pairs(self.Labels) do Label.TextStrokeTransparency = Number end end
function ESPLibrary:SetFont(Font) self.Font = Font for _, Label in pairs(self.Labels) do Label.Font = Font end end
function ESPLibrary:SetOutlineColor(Color) self.OutlineColor = Color end
function ESPLibrary:SetRainbow(Value) self.Rainbow = Value end
function ESPLibrary:SetShowDistance(Value) self.ShowDistance = Value end
function ESPLibrary:SetMatchColors(Value) self.MatchColors = Value end
function ESPLibrary:SetTracers(Value) self.Tracers = Value ESPTracersFrame.Visible = Value end
function ESPLibrary:SetArrows(Value) self.Arrows = Value ESPArrowsFrame.Visible = Value end
function ESPLibrary:SetArrowRadius(Value) self.ArrowRadius = Value end
function ESPLibrary:SetTracerOrigin(Value) self.TracerOrigin = Value end
function ESPLibrary:SetDistanceSizeRatio(Value) self.DistanceSizeRatio = Value end
function ESPLibrary:SetTracerSize(Value) self.TracerSize = 0.5 * Value end

function ESPLibrary:Unload()
    if self.Unloaded then return end
    self.Unloaded = true
    -- FPS FIX: Disconnect centralized render loop
    if self.RenderConnection then self.RenderConnection:Disconnect() self.RenderConnection = nil end
    for _, Object in pairs(self.Objects) do self:RemoveESP(Object) end
    for _, Conns in pairs(self.ConnectionsTable) do for _, Conn in ipairs(Conns) do Conn:Disconnect() end end
    if self.RainbowConnection then self.RainbowConnection:Disconnect() end
    if self.CameraConnection then self.CameraConnection:Disconnect() end
    ESPScreenGui.Enabled = false
end

-- FPS FIX: Store connections on library table for proper cleanup
ESPLibrary.RainbowConnection = ESPRunService.RenderStepped:Connect(function(Delta)
    RainbowState.Step = RainbowState.Step + Delta
    if RainbowState.Step >= (1 / 60) then
        RainbowState.Step = 0
        RainbowState.HueSetup = RainbowState.HueSetup + (1 / 400)
        if RainbowState.HueSetup > 1 then RainbowState.HueSetup = 0 end
        RainbowState.Hue = RainbowState.HueSetup
        RainbowState.Color = Color3.fromHSV(RainbowState.Hue, 0.8, 1)
        ESPLibrary.RainbowColor = RainbowState.Color
    end
end)

ESPLibrary.CameraConnection = ESPWorkspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    ESPCamera = ESPWorkspace.CurrentCamera
end)

getgenv().RushHub.ESPLibrary = ESPLibrary

-- ════════════════════════════════════════════════════════════════
-- INTERFACE (inlined — Obsidian library still fetched from GitHub)
-- Credits modified: only ar0sla (purple) + player (green)
-- ════════════════════════════════════════════════════════════════
local ObsidianBaseUrl = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/"

local Interface = {
    Library = getgenv().Library,
    SaveManager = getgenv().SaveManager,
    ThemeManager = getgenv().ThemeManager,
}

Interface.ThemeManager.BuiltInThemes = {
    ["Default"]        = { 1,  { FontColor = "ffffff", MainColor = "1c1c1c", AccentColor = "0055ff", BackgroundColor = "141414", OutlineColor = "323232" } },
    ["BBot"]           = { 2,  { FontColor = "ffffff", MainColor = "1e1e1e", AccentColor = "7e48a3", BackgroundColor = "232323", OutlineColor = "141414" } },
    ["Fatality"]       = { 3,  { FontColor = "ffffff", MainColor = "1e1842", AccentColor = "c50754", BackgroundColor = "191335", OutlineColor = "3c355d" } },
    ["Jester"]         = { 4,  { FontColor = "ffffff", MainColor = "242424", AccentColor = "db4467", BackgroundColor = "1c1c1c", OutlineColor = "373737" } },
    ["Mint"]           = { 5,  { FontColor = "ffffff", MainColor = "242424", AccentColor = "3db488", BackgroundColor = "1c1c1c", OutlineColor = "373737" } },
    ["Tokyo Night"]    = { 6,  { FontColor = "ffffff", MainColor = "191925", AccentColor = "6759b3", BackgroundColor = "16161f", OutlineColor = "323232" } },
    ["Ubuntu"]         = { 7,  { FontColor = "ffffff", MainColor = "3e3e3e", AccentColor = "e2581e", BackgroundColor = "323232", OutlineColor = "191919" } },
    ["Quartz"]         = { 8,  { FontColor = "ffffff", MainColor = "232330", AccentColor = "426e87", BackgroundColor = "1d1b26", OutlineColor = "27232f" } },
    ["Nord"]           = { 9,  { FontColor = "eceff4", MainColor = "3b4252", AccentColor = "88c0d0", BackgroundColor = "2e3440", OutlineColor = "4c566a" } },
    ["Dracula"]        = { 10, { FontColor = "f8f8f2", MainColor = "44475a", AccentColor = "ff79c6", BackgroundColor = "282a36", OutlineColor = "6272a4" } },
    ["Monokai"]        = { 11, { FontColor = "f8f8f2", MainColor = "272822", AccentColor = "f92672", BackgroundColor = "1e1f1c", OutlineColor = "49483e" } },
    ["Gruvbox"]        = { 12, { FontColor = "ebdbb2", MainColor = "3c3836", AccentColor = "fb4934", BackgroundColor = "282828", OutlineColor = "504945" } },
    ["Solarized"]      = { 13, { FontColor = "839496", MainColor = "073642", AccentColor = "cb4b16", BackgroundColor = "002b36", OutlineColor = "586e75" } },
    ["Catppuccin"]     = { 14, { FontColor = "d9e0ee", MainColor = "302d41", AccentColor = "f5c2e7", BackgroundColor = "1e1e2e", OutlineColor = "575268" } },
    ["One Dark"]       = { 15, { FontColor = "abb2bf", MainColor = "282c34", AccentColor = "c678dd", BackgroundColor = "21252b", OutlineColor = "5c6370" } },
    ["Cyberpunk"]      = { 16, { FontColor = "f9f9f9", MainColor = "262335", AccentColor = "00ff9f", BackgroundColor = "1a1a2e", OutlineColor = "413c5e" } },
    ["Oceanic Next"]   = { 17, { FontColor = "d8dee9", MainColor = "1b2b34", AccentColor = "6699cc", BackgroundColor = "16232a", OutlineColor = "343d46" } },
    ["Material"]       = { 18, { FontColor = "eeffff", MainColor = "212121", AccentColor = "82aaff", BackgroundColor = "151515", OutlineColor = "424242" } },
}

-- InfoTab (inlined, de-obfuscated, rebranded)
Interface.ApplyInfoTab = function() end

-- SettingsTab (inlined, rebranded)
Interface.ApplySettingsTab = function(Window)
    local function CloneReference(Object)
        if getgenv().RushHub and getgenv().RushHub.Environment.cloneref then
            return getgenv().RushHub.Environment.cloneref(Object)
        else return Object end
    end
    local Services = setmetatable({}, { __index = function(_, Name) return CloneReference(game:GetService(Name)) end })
    local Library = getgenv().RushHub.Interface.Library
    local SaveManager = getgenv().RushHub.Interface.SaveManager
    local ThemeManager = getgenv().RushHub.Interface.ThemeManager
    local Toggles = Library.Toggles
    local Options = Library.Options

    local SettingsTab = Window:AddTab("Settings", "settings")
    local MenuGroup = SettingsTab:AddLeftGroupbox("Menu", "menu")

    MenuGroup:AddToggle("KeybindMenuOpen", {
        Default = Library.KeybindFrame.Visible, Text = "Open Keybind Menu",
        Callback = function(value) Library.KeybindFrame.Visible = value end,
    })
    MenuGroup:AddToggle("ShowCustomCursor", {
        Text = "Custom Cursor", Default = false,
        Callback = function(Value) Library.ShowCustomCursor = Value end,
    })
    MenuGroup:AddDropdown("DPIDropdown", {
        Values = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" }, Default = "100%", Text = "DPI Scale",
        Callback = function(Value)
            Value = Value:gsub("%%", "")
            Library:SetDPIScale(tonumber(Value))
        end,
    })
    MenuGroup:AddDivider()
    MenuGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu keybind" })
    MenuGroup:AddButton("Unload", function() Library:Unload() end)

    Library.ToggleKeybind = Options.MenuKeybind
    ThemeManager:SetLibrary(Library)
    SaveManager:SetLibrary(Library)
    SaveManager:IgnoreThemeSettings()
    SaveManager:SetIgnoreIndexes({"MenuKeybind"})
    ThemeManager:SetFolder("ZRHUB")
    SaveManager:SetFolder("ZRHUB/Doors")
    SaveManager:BuildConfigSection(SettingsTab)
    ThemeManager:ApplyToTab(SettingsTab)
    ThemeManager:ApplyTheme("Jester")

    local CreditsTab = Window:AddTab("Credits", "user")
    local CreditsBox = CreditsTab:AddLeftGroupbox("Credits", "user")
    CreditsBox:AddLabel("Made by tung zo1os", true)
    CreditsBox:AddButton({
        Text = "Copy Discord Link",
        Func = function()
            pcall(setclipboard or toclipboard, "https://discord.gg/TCuMcKy9j4")
            Library:Notify({ Title = "Copied!", Description = "Discord link copied.", Time = 3 })
        end,
    })
end

getgenv().RushHub.Interface = Interface

-- ════════════════════════════════════════════════════════════════
-- STX NOTIFICATION LIBRARY (inlined)
-- ════════════════════════════════════════════════════════════════
local STXGui = game:GetService("CoreGui"):FindFirstChild("STX_Nofitication")
if not STXGui then
    STXGui = Instance.new("ScreenGui")
    local Layout = Instance.new("UIListLayout")
    STXGui.Name = "STX_Nofitication"
    STXGui.Parent = game.CoreGui
    STXGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    STXGui.ResetOnSpawn = false
    Layout.Name = "STX_NofiticationUIListLayout"
    Layout.Parent = STXGui
    Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
end

local STX = {}
function STX:Notify(nofdebug, middledebug, all)
    local SelectedType = string.lower(tostring(middledebug.Type))
    local ambientShadow = Instance.new("ImageLabel")
    local Window = Instance.new("Frame")
    local Outline_A = Instance.new("Frame")
    local WindowTitle = Instance.new("TextLabel")
    local WindowDescription = Instance.new("TextLabel")

    ambientShadow.Name = "ambientShadow"
    ambientShadow.Parent = STXGui
    ambientShadow.AnchorPoint = Vector2.new(0.5, 0.5)
    ambientShadow.BackgroundTransparency = 1.000
    ambientShadow.BorderSizePixel = 0
    ambientShadow.Position = UDim2.new(0.91525954, 0, 0.936809778, 0)
    ambientShadow.Size = UDim2.new(0, 0, 0, 0)
    ambientShadow.Image = "rbxassetid://1316045217"
    ambientShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    ambientShadow.ImageTransparency = 0.400
    ambientShadow.ScaleType = Enum.ScaleType.Slice
    ambientShadow.SliceCenter = Rect.new(10, 10, 118, 118)

    Window.Name = "Window"
    Window.Parent = ambientShadow
    Window.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    Window.BorderSizePixel = 0
    Window.Position = UDim2.new(0, 5, 0, 5)
    Window.Size = UDim2.new(0, 230, 0, 80)
    Window.ZIndex = 2

    Outline_A.Name = "Outline_A"
    Outline_A.Parent = Window
    Outline_A.BackgroundColor3 = middledebug.OutlineColor
    Outline_A.BorderSizePixel = 0
    Outline_A.Position = UDim2.new(0, 0, 0, 25)
    Outline_A.Size = UDim2.new(0, 230, 0, 2)
    Outline_A.ZIndex = 5

    WindowTitle.Name = "WindowTitle"
    WindowTitle.Parent = Window
    WindowTitle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    WindowTitle.BackgroundTransparency = 1.000
    WindowTitle.BorderSizePixel = 0
    WindowTitle.Position = UDim2.new(0, 8, 0, 2)
    WindowTitle.Size = UDim2.new(0, 222, 0, 22)
    WindowTitle.ZIndex = 4
    WindowTitle.Font = Enum.Font.GothamSemibold
    WindowTitle.Text = nofdebug.Title
    WindowTitle.TextColor3 = Color3.fromRGB(220, 220, 220)
    WindowTitle.TextSize = 12.000
    WindowTitle.TextXAlignment = Enum.TextXAlignment.Left

    WindowDescription.Name = "WindowDescription"
    WindowDescription.Parent = Window
    WindowDescription.BackgroundTransparency = 1.000
    WindowDescription.BorderSizePixel = 0
    WindowDescription.Position = UDim2.new(0, 8, 0, 34)
    WindowDescription.Size = UDim2.new(0, 216, 0, 40)
    WindowDescription.ZIndex = 4
    WindowDescription.Font = Enum.Font.GothamSemibold
    WindowDescription.Text = nofdebug.Description
    WindowDescription.TextColor3 = Color3.fromRGB(180, 180, 180)
    WindowDescription.TextSize = 12.000
    WindowDescription.TextWrapped = true
    WindowDescription.TextXAlignment = Enum.TextXAlignment.Left
    WindowDescription.TextYAlignment = Enum.TextYAlignment.Top

    if SelectedType == "default" then
        ambientShadow:TweenSize(UDim2.new(0, 240, 0, 90), "Out", "Linear", 0.2)
        Window.Size = UDim2.new(0, 230, 0, 80)
        if typeof(middledebug.Time) == "Instance" then
            middledebug.Time.Destroying:Wait()
        else
            Outline_A:TweenSize(UDim2.new(0, 0, 0, 2), "Out", "Linear", middledebug.Time)
            wait(middledebug.Time)
        end
        ambientShadow:TweenSize(UDim2.new(0, 0, 0, 0), "Out", "Linear", 0.2)
        wait(0.2)
        ambientShadow:Destroy()
    elseif SelectedType == "image" then
        ambientShadow:TweenSize(UDim2.new(0, 240, 0, 90), "Out", "Linear", 0.2)
        Window.Size = UDim2.new(0, 230, 0, 80)
        WindowTitle.Position = UDim2.new(0, 24, 0, 2)
        local ImageButton = Instance.new("ImageButton")
        ImageButton.Parent = Window
        ImageButton.BackgroundTransparency = 1.000
        ImageButton.BorderSizePixel = 0
        ImageButton.Position = UDim2.new(0, 4, 0, 4)
        ImageButton.Size = UDim2.new(0, 18, 0, 18)
        ImageButton.ZIndex = 5
        ImageButton.AutoButtonColor = false
        ImageButton.Image = all.Image
        ImageButton.ImageColor3 = all.ImageColor
        if typeof(middledebug.Time) == "Instance" then
            middledebug.Time.Destroying:Wait()
        else
            Outline_A:TweenSize(UDim2.new(0, 0, 0, 2), "Out", "Linear", middledebug.Time)
            wait(middledebug.Time)
        end
        ambientShadow:TweenSize(UDim2.new(0, 0, 0, 0), "Out", "Linear", 0.2)
        wait(0.2)
        ambientShadow:Destroy()
    elseif SelectedType == "option" then
        ambientShadow:TweenSize(UDim2.new(0, 240, 0, 110), "Out", "Linear", 0.2)
        Window.Size = UDim2.new(0, 230, 0, 100)
        local Uncheck = Instance.new("ImageButton")
        local Check = Instance.new("ImageButton")
        Uncheck.Name = "Uncheck"
        Uncheck.Parent = Window
        Uncheck.BackgroundTransparency = 1.000
        Uncheck.BorderSizePixel = 0
        Uncheck.Position = UDim2.new(0, 7, 0, 76)
        Uncheck.Size = UDim2.new(0, 18, 0, 18)
        Uncheck.ZIndex = 5
        Uncheck.AutoButtonColor = false
        Uncheck.Image = "http://www.roblox.com/asset/?id=6031094678"
        Uncheck.ImageColor3 = Color3.fromRGB(255, 84, 84)
        Check.Name = "Check"
        Check.Parent = Window
        Check.BackgroundTransparency = 1.000
        Check.BorderSizePixel = 0
        Check.Position = UDim2.new(0, 28, 0, 76)
        Check.Size = UDim2.new(0, 18, 0, 18)
        Check.ZIndex = 5
        Check.AutoButtonColor = false
        Check.Image = "http://www.roblox.com/asset/?id=6031094667"
        Check.ImageColor3 = Color3.fromRGB(83, 230, 50)
        local StillThere = true
        local function Unchecked()
            pcall(function() all.Callback(false) end)
            ambientShadow:TweenSize(UDim2.new(0, 0, 0, 0), "Out", "Linear", 0.2)
            wait(0.2) ambientShadow:Destroy() StillThere = false
        end
        local function Checked()
            pcall(function() all.Callback(true) end)
            ambientShadow:TweenSize(UDim2.new(0, 0, 0, 0), "Out", "Linear", 0.2)
            wait(0.2) ambientShadow:Destroy() StillThere = false
        end
        Uncheck.MouseButton1Click:Connect(Unchecked)
        Check.MouseButton1Click:Connect(Checked)
        Outline_A:TweenSize(UDim2.new(0, 0, 0, 2), "Out", "Linear", middledebug.Time)
        wait(middledebug.Time)
        if StillThere then
            ambientShadow:TweenSize(UDim2.new(0, 0, 0, 0), "Out", "Linear", 0.2)
            wait(0.2) ambientShadow:Destroy()
        end
    end
end

-- ════════════════════════════════════════════════════════════════
-- FPS & PING STATS OVERLAY (PulseHub-style)
-- ════════════════════════════════════════════════════════════════
local StatsService = game:GetService("Stats")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local StatsGui = Instance.new("ScreenGui")
StatsGui.Name = ESPLibrary:GenerateRandomString()
StatsGui.ResetOnSpawn = false
StatsGui.IgnoreGuiInset = true
StatsGui.DisplayOrder = 32766
StatsGui.Parent = GetHiddenUI()
StatsGui.Enabled = false -- (FPS / ping overlay removed)

local StatsFrame = Instance.new("Frame")
StatsFrame.Name = "StatsFrame"
StatsFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
StatsFrame.BackgroundTransparency = 0.15
StatsFrame.BorderSizePixel = 0
StatsFrame.Position = UDim2.new(0, 8, 0, 8)
StatsFrame.Size = UDim2.new(0, 160, 0, 58)
StatsFrame.Parent = StatsGui

local StatsCorner = Instance.new("UICorner")
StatsCorner.CornerRadius = UDim.new(0, 6)
StatsCorner.Parent = StatsFrame

local StatsStroke = Instance.new("UIStroke")
StatsStroke.Color = Color3.fromRGB(0, 255, 157)
StatsStroke.Thickness = 1
StatsStroke.Transparency = 0.5
StatsStroke.Parent = StatsFrame

local StatsGradient = Instance.new("UIGradient")
StatsGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 157)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 170, 255)),
})
StatsGradient.Rotation = 90
StatsGradient.Parent = StatsStroke

local FPSLabel = Instance.new("TextLabel")
FPSLabel.Name = "FPS"
FPSLabel.BackgroundTransparency = 1
FPSLabel.Position = UDim2.new(0, 8, 0, 4)
FPSLabel.Size = UDim2.new(1, -16, 0, 20)
FPSLabel.Font = Enum.Font.GothamBold
FPSLabel.Text = "FPS: 60"
FPSLabel.TextColor3 = Color3.fromRGB(0, 255, 157)
FPSLabel.TextSize = 14
FPSLabel.TextXAlignment = Enum.TextXAlignment.Left
FPSLabel.Parent = StatsFrame

local PingLabel = Instance.new("TextLabel")
PingLabel.Name = "Ping"
PingLabel.BackgroundTransparency = 1
PingLabel.Position = UDim2.new(0, 8, 0, 26)
PingLabel.Size = UDim2.new(1, -16, 0, 20)
PingLabel.Font = Enum.Font.GothamBold
PingLabel.Text = "Ping: 0ms"
PingLabel.TextColor3 = Color3.fromRGB(0, 170, 255)
PingLabel.TextSize = 14
PingLabel.TextXAlignment = Enum.TextXAlignment.Left
PingLabel.Parent = StatsFrame

local FPSSmoothed = 60
local LastPingCheck = 0
local CurrentPing = 0
local Frames = 0
local LastFPSTime = tick()

RunService.RenderStepped:Connect(function()
    Frames += 1
    local Now = tick()
    local Elapsed = Now - LastFPSTime
    if Elapsed >= 0.5 then
        local RawFPS = Frames / Elapsed
        FPSSmoothed = FPSSmoothed * 0.7 + RawFPS * 0.3
        Frames = 0
        LastFPSTime = Now
        local FPSColor = FPSSmoothed >= 50 and Color3.fromRGB(0, 255, 157) or FPSSmoothed >= 30 and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(255, 60, 60)
        FPSLabel.Text = string.format("FPS: %.0f", FPSSmoothed)
        FPSLabel.TextColor3 = FPSColor
    end
    if Now - LastPingCheck >= 1 then
        LastPingCheck = Now
        local Success, PingValue = pcall(function()
            return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if Success and typeof(PingValue) == "number" then
            CurrentPing = PingValue
        end
        local PingColor = CurrentPing <= 100 and Color3.fromRGB(0, 170, 255) or CurrentPing <= 200 and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(255, 60, 60)
        PingLabel.Text = string.format("Ping: %dms", CurrentPing)
        PingLabel.TextColor3 = PingColor
    end
end)

-- ════════════════════════════════════════════════════════════════
-- USER DATA & INITIALIZATION
-- ════════════════════════════════════════════════════════════════
local RushHub = getgenv().RushHub

local function CloneReference(Object)
    if RushHub and RushHub.Environment.cloneref then
        return RushHub.Environment.cloneref(Object)
    end
    return Object
end

local Services = setmetatable({}, {
    __index = function(Self, Name)
        return CloneReference(game:GetService(Name))
    end
})

if RushHub.Environment.writefile and RushHub.Environment.readfile then
    if not RushHub.Environment.isfile("RushHub/UserData.json") then
        local Data = { TotalExecutions = 0, UILibrary = "Obsidian" }
        RushHub.Environment.writefile("RushHub/UserData.json", Services.HttpService:JSONEncode(Data))
    end
    local UserData = RushHub.Environment.readfile("RushHub/UserData.json")
    local Decoded = Services.HttpService:JSONDecode(UserData)
    if not Decoded.TotalExecutions then Decoded.TotalExecutions = 0 end
    Decoded.TotalExecutions = Decoded.TotalExecutions + 1
    if not Decoded.UILibrary then Decoded.UILibrary = "Obsidian" end
    RushHub.TotalExecutions = Decoded.TotalExecutions
    RushHub.UILibrary = Decoded.UILibrary
    RushHub.Environment.writefile("RushHub/UserData.json", Services.HttpService:JSONEncode(Decoded))
end

RushHub.SavePath = "Doors/Game"

local Library = RushHub.Interface.Library
local SaveManager = RushHub.Interface.SaveManager
local ThemeManager = RushHub.Interface.ThemeManager

local Toggles = Library.Toggles
local Options = Library.Options
-- ════════════════════════════════════════════════════════════════
-- PART 2: Variables, Tables, Notifications, Utilities, UI Start
-- ════════════════════════════════════════════════════════════════

RushHub.Analytics = {}

-- archives locals
local DroneWalkedIntoParents = {}
local DroneConnection = nil
local DronesStampedeParents = {}
local DronesStampedeConnection = nil
local AlmaConnection = nil
local ScribblesHook = nil
local WaterParts = {}
local WaterConnection = nil
local ForgetMeNotConnection
local ForgetMeNotSavedRoom
local ForgetMeNotProcessing = {}
local ForgetMeNotSolvedRooms = {}
local ForgetMeNotStorage
local ForgetMeNotRoomCount = 0
local ForgetMeNotHasSolved = false
local AntiScribbles_OldNamecall
local AntiScribbles_IsHooked = false
local TimeShowerConnection = nil
local TimeShowerClone = nil
local TimeShowerSourceLabel = nil
local TimeShowerLabel = nil
local TimeShowerToken = 0
local BypassDronesStampedeConnection
local AntiClosetTrash_Connection
local AntiRansom_Connection
local AntiScribbles_Connection
local WaterBypassConnection
local ForgetMeNotRunning = false
local ForgetMeNotNotified = {}

local Globals = {}
local Connections = {}
local ESPConnections = {}
local Groupboxes = {}
local FakePrompts = {}
local Functions = {}
local PartProperties = {}

local Objects = {
    Prompts = {},
    Objectives = {},
    Doors = {},
    HidingSpots = {},
    Entities = {},
    SeekObstructions = {},
    Items = {},
    Chests = {},
    Currency = {},
    Ladders = {},
    Obstructions = {},
    EventTriggers = {},
    JumpscareModules = {},
    SeekHighlights = {},
    EyestalkHighlights = {},
    SeekNodes = {},
    SeekDuckBoards = {},
    SeekBridges = {},
    PathLights = {}
}

Globals.IncompatibleMessage = "Your executor doesn't support this feature."

Functions.CheckCompatability = function(Array)
    for _, Name in Array do
        if not RushHub.Environment[Name] then
            return false
        end
    end
    return true
end

local Entities = {
    ["DronesStampede"] = {
        Alias = "DronesStampede",
        NotifyMessage = { Title = "Entity 'Drones Stampede' has spawned.", Body = "Find a hiding spot." }
    },
    ["TellerRig"] = {
        Alias = "Teller",
        NotifyMessage = { Title = "Entity 'Teller' has spawned.", Body = "Dont worry, hes only annoying." }
    },
    ["Scribbles"] = {
        Alias = "Scribbles",
        NotifyMessage = { Title = "Entity 'Scribbles' has spawned.", Body = "Find a hiding spot." }
    },
    ["BashMoving"] = {
        Alias = "Bash",
        NotifyMessage = { Title = "Entity 'Bash' has spawned.", Body = "Find a hiding spot."}
    },
    ["RushMoving"] = {
        Alias = "Rush",
        NotifyMessage = { Title = "Entity 'Rush' has spawned.", Body = "Find a hiding spot." }
    },
    ["AmbushMoving"] = {
        Alias = "Ambush",
        NotifyMessage = { Title = "Entity 'Ambush' has spawned.", Body = "Find a hiding spot." }
    },
    ["Eyes"] = {
        Alias = "Eyes",
        NotifyMessage = { Title = "Entity 'Eyes' has spawned.", Body = "Avoid looking at it." }
    },
    ["Lookman"] = {
        Alias = "Eyes",
        NotifyMessage = { Title = "Entity 'Eyes' has spawned.", Body = "Avoid looking at it." }
    },
    ["BackdoorRush"] = {
        Alias = "Blitz",
        NotifyMessage = { Title = "Entity 'Blitz' has spawned.", Body = "Find a hiding spot." }
    },
    ["BackdoorLookman"] = {
        Alias = "Lookman",
        NotifyMessage = { Title = "Entity 'Lookman' has spawned.", Body = "Avoid looking at its eyes." }
    },
    ["Groundskeeper"] = {
        Alias = "Groundskeeper",
        NotifyMessage = { Title = "Entity 'Groundskeeper' has spawned.", Body = "Avoid stepping on the grass." }
    },
    ["A60"] = {
        Alias = "A-60",
        NotifyMessage = { Title = "Entity 'A-60' has spawned.", Body = "Find a hiding spot." }
    },
    ["A120"] = {
        Alias = "A-120",
        NotifyMessage = { Title = "Entity 'A-120' has spawned.", Body = "Find a hiding spot." }
    },
    ["GloombatSwarm"] = {
        Alias = "Gloombat Swarm",
        NotifyMessage = { Title = "Entity 'Gloombat Swarm' has spawned.", Body = "Keep all light sources turned off." }
    },
    ["GlitchRush"] = {
        Alias = "RNIUSHCG==",
        NotifyMessage = { Title = "Entity 'RNIUSHCG==' has spawned.", Body = "Find a hiding spot." }
    },
    ["GlitchAmbush"] = {
        Alias = "AR0xMBUSH",
        NotifyMessage = { Title = "Entity 'AR0xMBUSH' has spawned.", Body = "Find a hiding spot." }
    },
    ["MonumentEntity"] = {
        Alias = "Monument",
        NotifyMessage = { Title = "Entity 'Monument' has spawned.", Body = "It can't move while you are looking at it." }
    },
    ["JeffTheKiller"] = {
        Alias = "Jeff the Killer",
        NotifyMessage = { Title = "Entity 'Jeff the Killer' has spawned.", Body = "Avoid touching him." }
    },
    ["CustomEntity"] = {
        Alias = "Custom Entity",
        NotifyMessage = { Title = "Entity 'Custom Entity' has spawned.", Body = "Find a hiding spot." }
    },
    ["FrozenAmbush"] = {
        Alias = "Frozen Ambush",
        NotifyMessage = { Title = "Entity 'Frozen Ambush' has spawned.", Body = "Find a hiding spot." }
    },
    ["SallyMoving"] = {
        Alias = "Sally",
        NotifyMessage = { Title = "Entity 'Sally' has spawned.", Body = "Drop an item for her." }
    }
}

local EntityIcons = {
    ["RushMoving"]      = "rbxassetid://10716032262",
    ["AmbushMoving"]    = "rbxassetid://10110576663",
    ["A60"]             = "rbxassetid://12571092295",
    ["A120"]            = "rbxassetid://12711591665",
    ["BackdoorRush"]    = "rbxassetid://16602023490",
    ["Eyes"]            = "rbxassetid://10183704772",
    ["Lookman"]         = "rbxassetid://10183704772",
    ["BackdoorLookman"] = "rbxassetid://16764872677",
    ["GloombatSwarm"]   = "rbxassetid://79221203116470",
    ["Halt"]            = "rbxassetid://11331795398",
    ["JeffTheKiller"]   = "rbxassetid://94479432156278",
    ["GlitchRush"]      = "rbxassetid://73859273102919",
    ["GlitchAmbush"]    = "rbxassetid://88369678433359",
    ["SallyMoving"]     = "rbxassetid://10840888070",
    ["MonumentEntity"]  = "rbxassetid://88933556873017",
    ["Groundskeeper"]   = "rbxassetid://114991380115557"
}

local ItemNames = {
    ["SallyToyObtain"]    = "Sally Toy",
    ["Leftovers"]         = "Lunch Box",
    ["HoneyPot"]          = "Honey Pot",
    ["FihFlakes"]         = "Fih Food",
    ["SecretCD"]          = "CD Disc",
    ["Pizza"]             = "Pizza",
    ["PaperPlanePickup"]  = "Paper Plane",
    ["Lighter"]           = "Lighter",
    ["Flashlight"]        = "Flashlight",
    ["Lockpick"]          = "Lockpicks",
    ["Vitamins"]          = "Vitamins",
    ["Bandage"]           = "Bandage",
    ["StarVial"]          = "Starlight Vial",
    ["StarBottle"]        = "Starlight Bottle",
    ["StarJug"]           = "Starlight Barrel",
    ["Shakelight"]        = "Gummy Flashlight",
    ["Straplight"]        = "Straplight",
    ["Bulklight"]         = "Spotlight",
    ["Battery"]           = "Battery",
    ["Candle"]            = "Candle",
    ["Crucifix"]          = "Crucifix",
    ["CrucifixWall"]      = "Crucifix",
    ["Glowsticks"]        = "Glowstick",
    ["SkeletonKey"]       = "Skeleton Key",
    ["Candy"]             = "Candy",
    ["ShieldMini"]        = "Mini Shield Potion",
    ["ShieldBig"]         = "Big Shield Potion",
    ["BandagePack"]       = "Bandage Pack",
    ["BatteryPack"]       = "Battery Pack",
    ["RiftCandle"]        = "Moonlight Candle",
    ["LaserPointer"]      = "Laser Pointer",
    ["HolyGrenade"]       = "Holy Hand Grenade",
    ["Shears"]            = "Shears",
    ["Smoothie"]          = "Smoothie",
    ["Cheese"]            = "Cheese",
    ["Bread"]             = "Bread",
    ["AlarmClock"]        = "Alarm Clock",
    ["RiftSmoothie"]      = "Moonlight Smoothie",
    ["GweenSoda"]         = "Gween Soda",
    ["GlitchCube"]        = "Glitch Fragment",
    ["Scanner"]           = "Tablet",
    ["Bomb"]              = "Bomb",
    ["Knockbomb"]         = "Knockbomb",
    ["Nanner"]            = "Nanner",
    ["BigBomb"]           = "Big Bomb",
    ["SnakeBox"]          = "Hiding Box",
    ["GoldGun"]           = "Golden Gun",
    ["StopSign"]          = "Stop Sign",
    ["TipJar"]            = "Tip Jar",
    ["Lantern"]           = "Lantern",
    ["IronKey"]           = "Iron Key",
    ["LotusPetal"]        = "Lotus Petal",
    ["Compass"]           = "Compass",
    ["LotusPetalPickup"]  = "Lotus Petal",
    ["LanternLitItem"]    = "Lantern",
    ["KeyIron"]           = "Iron Key",
    ["IronKeyForCrypt"]   = "Iron Key",
    ["LotusHolder"]       = "Lotus Petal",
    ["Multitool"]         = "Multitool",
    ["RiftJar"]           = "Rift Jar",
    ["AloeVera"]          = "Aloe Vera",
    ["Donut"]             = "Donut",
    ["Lotus"]             = "Lotus",
    ["BoxingGloves"]      = "Boxing Gloves"
}

local CutsceneNames = {
    "Figure", "FigureEnd", "FigureHotelEnd", "FigureHotelFire",
    "SeekIntroFools", "SeekIntroHotel", "SeekIntroMines", "SeekIntroMines2",
    "SerewSeekDrain", "SewerSeekLower", "GrumbleNestEnd", "EyestalkIntro",
}

local Character
local Humanoid
local RootPart
local Collision
local CollisionClone
local CollisionPart
local CollisionPartClone
local Camera
local LocalPlayer = Services.Players.LocalPlayer

local RemotesFolder   = Services.ReplicatedStorage:FindFirstChild("RemotesFolder")
local LiveModifiers   = Services.ReplicatedStorage:FindFirstChild("LiveModifiers")
local FloorReplicated = Services.ReplicatedStorage:FindFirstChild("FloorReplicated")
local CurrentRooms    = Services.Workspace:FindFirstChild("CurrentRooms")
local Drops           = Services.Workspace:FindFirstChild("Drops")
local GameData        = Services.ReplicatedStorage:WaitForChild("GameData")
local Floor           = GameData:WaitForChild("Floor").Value
local LatestRoom      = GameData:WaitForChild("LatestRoom")
local FinishedLoadingRoom = GameData:FindFirstChild("FinishedLoadingRoom")
local RunService = game:GetService("RunService")

if FinishedLoadingRoom then
    FinishedLoadingRoom:Destroy()
end

local function GetHiddenContainer()
    if Functions.CheckCompatability({"gethui"}) then
        return RushHub.Environment.gethui()
    end
    return Services.CoreGui
end

-- ════════════════════════════════════════════════════════════════
-- NOTIFICATION SYSTEM
-- ════════════════════════════════════════════════════════════════
local NotificationLibrary = {
    LiveNotifications = 0,
    Notifications = 1
}

local Container = Instance.new("ScreenGui")
Container.Name = RushHub.ESPLibrary:GenerateRandomString()
Container.Parent = GetHiddenContainer()
Container.DisplayOrder = 32767
Container.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

if not Library.Scheme then
    Library.Scheme = setmetatable({}, {
        __index = function(Self, Name)
            return Library[Name]
        end
    })
end

function NotificationLibrary:Notify(TitleText, Desc, Delay)
    task.spawn(function()
        local Notification = Instance.new("Frame")
        local Line = Instance.new("Frame")
        local Warning = Instance.new("ImageLabel")
        local UICorner = Instance.new("UICorner")
        local UICorner2 = Instance.new("UICorner")
        local Title = Instance.new("TextLabel")
        local Description = Instance.new("TextLabel")

        Notification.Name = "Notification"
        Notification.Parent = Container
        Notification.BackgroundColor3 = Library.Scheme.BackgroundColor
        Notification.BackgroundTransparency = 0.4
        Notification.BorderSizePixel = 0
        Notification.Position = UDim2.new(1, 5, 0, 60 + (60 * NotificationLibrary.LiveNotifications))
        Notification.Size = UDim2.new(0, 420, 0, 50)
        Notification:SetAttribute("ID", NotificationLibrary.Notifications)
        Notification:SetAttribute("CurrentPosition", Notification.Position)

        Line.Name = "Line"
        Line.Parent = Notification
        Line.BackgroundColor3 = Library.Scheme.AccentColor
        Line.BorderSizePixel = 0
        Line.Position = UDim2.new(0, 0, 1, -3)
        Line.Size = UDim2.new(0, 0, 0, 3)

        Warning.Name = "Warning"
        Warning.Parent = Notification
        Warning.BackgroundTransparency = 1
        Warning.Position = UDim2.new(0, 10, 0, 5)
        Warning.Size = UDim2.new(0, 40, 0, 40)
        Warning.Image = "rbxassetid://3944668821"
        Warning.ImageColor3 = Library.Scheme.AccentColor
        Warning.ScaleType = Enum.ScaleType.Fit

        UICorner.CornerRadius = UDim.new(0, 20)
        UICorner.Parent = Warning

        UICorner2.CornerRadius = UDim.new(0, 4)
        UICorner2.Parent = Notification

        Title.Name = "Title"
        Title.Parent = Notification
        Title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Title.BackgroundTransparency = 1
        Title.Position = UDim2.new(0, 60, 0.155, 0)
        Title.Size = UDim2.new(0, 205, 0, 15)
        Title.Text = TitleText or "..."
        Title.TextColor3 = Library.Scheme.FontColor
        Title.TextSize = 10
        Title.TextStrokeTransparency = 0.75
        Title.TextXAlignment = Enum.TextXAlignment.Left

        Description.Name = "Description"
        Description.Parent = Notification
        Description.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Description.BackgroundTransparency = 1
        Description.Position = UDim2.new(0, 60, 0.483, 0)
        Description.Size = UDim2.new(0, 205, 0, 18)
        Description.Text = Desc or "..."
        Description.TextColor3 = Library.Scheme.FontColor
        Description.TextTransparency = 0.1
        Description.TextSize = 10
        Description.TextStrokeTransparency = 0.75
        Description.TextXAlignment = Enum.TextXAlignment.Left

        NotificationLibrary.LiveNotifications += 1
        NotificationLibrary.Notifications += 1

        Services.TweenService:Create(
            Notification,
            TweenInfo.new(1, Enum.EasingStyle.Exponential),
            { Position = UDim2.new(1, -370, 0, Notification.Position.Y.Offset) }
        ):Play()

        task.wait(0.25)
        if typeof(Delay) == "Instance" then
            Delay.Destroying:Wait()
        else
            Services.TweenService:Create(
                Line,
                TweenInfo.new(Delay - 0.25, Enum.EasingStyle.Linear),
                { Size = UDim2.new(0, 400, 0, 3) }
            ):Play()
            task.wait(Delay - 0.25)
        end

        Notification:SetAttribute("Destroying", true)

        Services.TweenService:Create(
            Notification,
            TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
            { Position = UDim2.new(1, 5, 0, Notification.Position.Y.Offset) }
        ):Play()

        NotificationLibrary.LiveNotifications -= 1

        local NotifId = Notification:GetAttribute("ID")
        local NotifY = Notification:GetAttribute("CurrentPosition").Y.Offset

        for _, Object in Container:GetChildren() do
            if Object.Name == "Notification"
                and Object:GetAttribute("ID")
                and Object:GetAttribute("ID") > NotifId
                and Object:GetAttribute("Destroying") ~= true
                and Object.Position.Y.Offset ~= 60
            then
                local NewY = Object:GetAttribute("CurrentPosition").Y.Offset - 60
                Object:SetAttribute("CurrentPosition", UDim2.new(1, -450, 0, NewY))
                Services.TweenService:Create(
                    Object,
                    TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
                    { Position = UDim2.new(1, -370, 0, NewY) }
                ):Play()
            end
        end

        task.wait(0.75)
        Notification:Destroy()
    end)
end

Globals.DoorsNotify = function(NotifyOptions)
    local function PlaySound(Parent, SoundId, Volume)
        local Sound = Instance.new("Sound")
        Sound.SoundId = SoundId
        Sound.Volume = Volume or 1
        Sound.Parent = Parent
        task.spawn(function()
            task.wait(0.1)
            Sound:Play()
            Sound.Ended:Wait()
            Sound:Destroy()
        end)
    end

    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
    local UIContainer = PlayerGui:FindFirstChild("GlobalUI") or PlayerGui:FindFirstChild("MainUI")
    if not UIContainer then return end

    local AchievementsHolder = UIContainer:FindFirstChild("AchievementsHolder")
    if not AchievementsHolder then return end

    local Achievement = AchievementsHolder.Achievement:Clone()
    Achievement.Size = UDim2.new(0, 0, 0, 0)
    Achievement.Frame.Position = UDim2.new(1.1, 0, 0, 0)
    Achievement.Name = "LiveAchievement"
    Achievement.Visible = true

    Achievement.Frame.TextLabel.Text = NotifyOptions.Style or "NOTIFICATION"
    Achievement.Frame.Details.Title.Text = NotifyOptions.Title or "Sem Título"
    Achievement.Frame.Details.Desc.Text = NotifyOptions.Description or "Sem Descrição"
    Achievement.Frame.Details.Reason.Text = NotifyOptions.Reason or ""
    Achievement.Frame.ImageLabel.Image = (NotifyOptions.Image ~= "" and NotifyOptions.Image) or "rbxassetid://6023426923"

    local Color = NotifyOptions.Color or Color3.new(1, 1, 1)
    Achievement.Frame.TextLabel.TextColor3 = Color
    Achievement.Frame.UIStroke.Color = Color
    Achievement.Frame.Glow.ImageColor3 = Color
    Achievement.Parent = AchievementsHolder

    PlaySound(AchievementsHolder, "rbxassetid://10469938989", 1)

    task.spawn(function()
        Achievement:TweenSize(UDim2.new(1, 0, 0.2, 0), "In", "Quad", 0.8, true)
        task.wait(0.8)
        Achievement.Frame:TweenPosition(UDim2.new(0, 0, 0, 0), "Out", "Quad", 0.5, true)
        Services.TweenService:Create(
            Achievement.Frame.Glow,
            TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { ImageTransparency = 1 }
        ):Play()

        if typeof(NotifyOptions.Time) == "Instance" then
            NotifyOptions.Time.Destroying:Wait()
        else
            task.wait(NotifyOptions.Time or 5)
        end

        Achievement.Frame:TweenPosition(UDim2.new(1.1, 0, 0, 0), "In", "Quad", 0.5, true)
        task.wait(0.5)
        Achievement:TweenSize(UDim2.new(1, 0, -0.1, 0), "InOut", "Quad", 0.5, true)
        task.wait(0.5)
        Achievement:Destroy()
    end)
end

Globals.STX = STX

Functions.Notify = function(Settings)
    local HiddenContainer = GetHiddenContainer()
    if not Settings.Body then Settings.Body = "..." end

    if not Options.NotifyStyle or Options.NotifyStyle.Value == "ZRHUB" then
        local Sound = Instance.new("Sound", HiddenContainer)
        Sound.SoundId = "rbxassetid://8784885431"
        Sound.Volume = (Toggles.NotifyPlaySound and Toggles.NotifyPlaySound.Value and Options.NotifySoundVolume.Value) or (Toggles.NotifyPlaySound and 0 or 3)
        Sound.PlayOnRemove = true
        Sound:Destroy()
        NotificationLibrary:Notify(Settings.Title, Settings.Body, Settings.Time or 5)
    elseif Options.NotifyStyle.Value == "Doors" then
        local IsEntity = false
        local EntityName = ""
        for Index, Object in pairs(Entities) do
            if Object.NotifyMessage.Title == Settings.Title or Object.NotifyMessage.Body == Settings.Body then
                IsEntity = true
                EntityName = Index
            end
        end
        Globals.DoorsNotify({
            Title = "ZRHUB",
            Description = Settings.Title,
            Reason = Settings.Body,
            Style = IsEntity and "WARNING" or "NOTIFICATION",
            Color = IsEntity and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(255, 222, 189),
            Image = Settings.Image,
            Time = Settings.Time
        })
    elseif Options.NotifyStyle.Value == "STX" then
        local Sound = Instance.new("Sound", HiddenContainer)
        Sound.SoundId = "rbxassetid://4590657391"
        Sound.Volume = (Toggles.NotifyPlaySound and Toggles.NotifyPlaySound.Value and Options.NotifySoundVolume.Value) or (Toggles.NotifyPlaySound and 0 or 3)
        Sound.PlayOnRemove = true
        Sound:Destroy()

        if Settings.Image then
            Globals.STX:Notify(
                {Title = "ZRHUB", Description = Settings.Title .. "\n" .. Settings.Body},
                {OutlineColor = Library.Scheme.AccentColor, Time = Settings.Time or 5, Type = "image"},
                {Image = Settings.Image, ImageColor = Color3.fromRGB(255, 255, 255)}
            )
        else
            Globals.STX:Notify(
                {Title = "ZRHUB", Description = Settings.Title .. "\n" .. Settings.Body},
                {OutlineColor = Library.Scheme.AccentColor, Time = Settings.Time or 5, Type = "default"}
            )
        end
    else
        local Sound = Instance.new("Sound", HiddenContainer)
        Sound.SoundId = "rbxassetid://4590662766"
        Sound.Volume = (Toggles.NotifyPlaySound and Toggles.NotifyPlaySound.Value and Options.NotifySoundVolume.Value) or (Toggles.NotifyPlaySound and 0 or 3)
        Sound.PlayOnRemove = true
        Sound:Destroy()
        Library:OldNotify({ Title = Settings.Title, Description = Settings.Body, Time = Settings.Time })
    end
end

Functions.Caption = function(Text, PlaySound)
    if typeof(PlaySound) ~= "boolean" then PlaySound = true end
    local CaptionValue = Instance.new("NumberValue")
    local Caption = Globals.MainUI:WaitForChild("MainFrame"):WaitForChild("Caption"):Clone()
    local CaptionSound = Globals.MainUI:WaitForChild("Initiator"):WaitForChild("Main_Game"):WaitForChild("Reminder"):WaitForChild("Caption")
    local CaptionSoundClone = CaptionSound:Clone()
    CaptionSoundClone.Parent = CaptionSound.Parent
    CaptionSoundClone.Volume = 0.1

    Caption.Destroying:Connect(function() CaptionValue:Destroy() end)

    for _, Child in Globals.MainUI:GetChildren() do
        if Child.Name == "LiveCaption" then Child:Destroy() end
    end

    Caption.Parent = Globals.MainUI
    Caption.Visible = true
    Caption.Name = "LiveCaption"
    Caption.Text = Text

    if PlaySound then CaptionSoundClone:Play() end
    Services.Debris:AddItem(CaptionSoundClone, 5)

    local HolderTween = Services.TweenService:Create(CaptionValue, TweenInfo.new(3), { Value = 100 })
    HolderTween:Play()
    HolderTween.Completed:Connect(function()
        CaptionValue:Destroy()
        Services.TweenService:Create(Caption, TweenInfo.new(4, Enum.EasingStyle.Linear), { TextTransparency = 1 }):Play()
        Services.TweenService:Create(Caption, TweenInfo.new(4, Enum.EasingStyle.Linear), { TextStrokeTransparency = 1 }):Play()
    end)
end

Functions.GetHasteTime = function()
    local TimeRemaining = FloorReplicated.DigitalTimer.Value
    local Minutes = math.floor(TimeRemaining / 60)
    local Seconds = TimeRemaining - (Minutes * 60)
    local MinutesText = Minutes < 10 and ("0" .. tostring(Minutes)) or tostring(Minutes)
    local SecondsText = Seconds < 10 and ("0" .. tostring(Seconds)) or tostring(Seconds)
    return MinutesText .. ":" .. SecondsText
end

Library.OldNotify = Library.Notify
Library.Notify = function(Data, Body, Time)
    Functions.Notify({ Title = Body, Time = Time or 5 })
end

-- ════════════════════════════════════════════════════════════════
-- GAME LOAD WAIT
-- ════════════════════════════════════════════════════════════════
if not LocalPlayer.Character or not CurrentRooms:FindFirstChildOfClass("Model") then
    task.spawn(function()
        local HiddenUI = GetHiddenContainer()
        local LoadGui = Instance.new("ScreenGui")
        LoadGui.Name = RushHub.ESPLibrary:GenerateRandomString()
        LoadGui.ResetOnSpawn = false
        LoadGui.IgnoreGuiInset = true
        LoadGui.DisplayOrder = 32767
        LoadGui.Parent = HiddenUI

        local Frame = Instance.new("Frame")
        Frame.AnchorPoint = Vector2.new(0, 0.5)
        Frame.Position = UDim2.new(0, -360, 0.5, 0)
        Frame.Size = UDim2.new(0, 320, 0, 70)
        Frame.BackgroundColor3 = Color3.fromRGB(18, 11, 12)
        Frame.BackgroundTransparency = 0.05
        Frame.BorderSizePixel = 0
        Frame.Parent = LoadGui
        Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

        local Pad = Instance.new("UIPadding", Frame)
        Pad.PaddingLeft = UDim.new(0, 16)
        Pad.PaddingRight = UDim.new(0, 14)

        local Brand = Instance.new("TextLabel")
        Brand.BackgroundTransparency = 1
        Brand.Position = UDim2.new(0, 0, 0, 12)
        Brand.Size = UDim2.new(1, 0, 0, 16)
        Brand.Font = Enum.Font.Arcade
        Brand.Text = "ZRHUB"
        Brand.TextColor3 = Color3.fromRGB(225, 29, 46)
        Brand.TextSize = 16
        Brand.TextXAlignment = Enum.TextXAlignment.Left
        Brand.Parent = Frame

        local Msg = Instance.new("TextLabel")
        Msg.BackgroundTransparency = 1
        Msg.Position = UDim2.new(0, 0, 0, 34)
        Msg.Size = UDim2.new(1, 0, 0, 26)
        Msg.Font = Enum.Font.Arcade
        Msg.Text = "JOIN A GAME OR START A GAME"
        Msg.TextColor3 = Color3.fromRGB(236, 236, 236)
        Msg.TextSize = 17
        Msg.TextWrapped = true
        Msg.TextXAlignment = Enum.TextXAlignment.Left
        Msg.TextYAlignment = Enum.TextYAlignment.Top
        Msg.Parent = Frame

        -- different sound from the normal ZRHUB notify tone (swap the id for another if you want)
        pcall(function()
            local Sound = Instance.new("Sound", HiddenUI)
            Sound.SoundId = "rbxassetid://9046515361"
            Sound.Volume = 2.5
            Sound.PlayOnRemove = true
            Sound:Destroy()
        end)

        -- slide in from the left
        pcall(function()
            Services.TweenService:Create(Frame, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0, 16, 0.5, 0) }):Play()
        end)
        task.wait(4.5)
        -- slide back out to the left, then remove
        pcall(function()
            local out = Services.TweenService:Create(Frame, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = UDim2.new(0, -360, 0.5, 0) })
            out:Play()
            out.Completed:Wait()
        end)
        LoadGui:Destroy()
    end)

    while not LocalPlayer.Character or not CurrentRooms:FindFirstChildOfClass("Model") do
        task.wait()
    end
    task.wait(4)
end

if not RemotesFolder then
    if Services.ReplicatedStorage:FindFirstChild("EntityInfo") then
        RemotesFolder = Services.ReplicatedStorage:FindFirstChild("EntityInfo")
    elseif Services.ReplicatedStorage:FindFirstChild("Bricks") then
        RemotesFolder = Services.ReplicatedStorage:FindFirstChild("Bricks")
    end
end

if Floor == "Hotel" and RemotesFolder.Name == "Bricks" then
    Floor = "OldHotel"
end

if not LiveModifiers then
    LiveModifiers = Instance.new("Folder")
end

if not FloorReplicated then
    FloorReplicated = Instance.new("Folder")
end

-- ════════════════════════════════════════════════════════════════
-- FAKE EVENTS (remote hijacking for damage bypass)
-- ════════════════════════════════════════════════════════════════
local FakeEvents = {
    Screech = Instance.new("RemoteEvent"),
    Shade   = Instance.new("RemoteEvent"),
    A90     = Instance.new("RemoteEvent"),
    Surge   = Instance.new("RemoteEvent"),
}

FakeEvents.Screech.Name  = "Screech"
FakeEvents.Shade.Name    = "ShadeResult"
FakeEvents.A90.Name      = "A90"
FakeEvents.Surge.Name    = "SurgeRemote"

FakeEvents.Screech_Real = RemotesFolder:WaitForChild("Screech")
FakeEvents.Shade_Real   = RemotesFolder:WaitForChild("ShadeResult")
FakeEvents.A90_Real     = RemotesFolder:FindFirstChild("A90")
FakeEvents.Surge_Real   = RemotesFolder:FindFirstChild("SurgeRemote")

if RemotesFolder:FindFirstChild("FootstepRemoteThatWeNeed") then
    local RealRemote = RemotesFolder:FindFirstChild("FootstepRemoteThatWeNeed")
    RealRemote:Destroy()
    local FakeRemote = Instance.new("RemoteEvent", RemotesFolder)
    FakeRemote.Name = "FootstepRemoteThatWeNeed"
end

-- ════════════════════════════════════════════════════════════════
-- FOG HANDLING
-- ════════════════════════════════════════════════════════════════
Globals.FogInstances = {}
Globals.OldFog = Services.Lighting.FogEnd

for _, Object in Services.Lighting:GetChildren() do
    if Object:IsA("Atmosphere") then
        Object:SetAttribute("Density_Old", Object.Density)
        local AtmoConnection = Object:GetPropertyChangedSignal("Density"):Connect(function()
            if Object.Density ~= 0 then Object:SetAttribute("Density_Old", Object.Density) end
            if Toggles.RemoveCameraFog.Value then Object.Density = 0 end
        end)
        Object.Destroying:Once(function() AtmoConnection:Disconnect() end)
        table.insert(Connections, AtmoConnection)
        table.insert(Globals.FogInstances, Object)
    end
end

Globals.SeekNodesFolder = Instance.new("Folder", Services.Workspace)
Globals.SeekNodesFolder.Name = RushHub.ESPLibrary:GenerateRandomString()

Globals.RoomsNodesFolder = Instance.new("Folder", Services.Workspace)
Globals.RoomsNodesFolder.Name = RushHub.ESPLibrary:GenerateRandomString()

-- ════════════════════════════════════════════════════════════════
-- UTILITY FUNCTIONS
-- ════════════════════════════════════════════════════════════════
Functions.SendChat = function(Message)
    local Folder = Services.ReplicatedStorage:FindFirstChild("DefaultChatSystemEvents") or Instance.new("Folder")
    local Event = Folder:FindFirstChild("SayMessageRequest") or Instance.new("RemoteEvent")
    Event:FireServer(Message, "All")
    local Channel = (Services.TextChatService:FindFirstChild("TextChannels") and Services.TextChatService.TextChannels:FindFirstChild("RBXGeneral")) or Instance.new("TextChannel")
    Channel:SendAsync(Message)
end

Functions.IsCrouching = function()
    if Floor == "Fools" or Floor == "OldHotel" then
        return Character:GetAttribute("Crouching")
    end
    return CollisionPart.CollisionGroup == "PlayerCrouching"
end

Functions.GetInjuriesSpeed = function()
    return 0.075 * (Humanoid.MaxHealth - Humanoid.Health)
end

Functions.GetCurrentSpeed = function()
    local Speed = 15
    Speed += Character:GetAttribute("SpeedBoost") or 0
    Speed += Character:GetAttribute("SpeedBoostBehind") or 0
    Speed += Character:GetAttribute("SpeedBoostExtra") or 0
    Speed += (Floor == "Party" and 10 or 0)
    Speed += (LiveModifiers:FindFirstChild("PlayerFast") and 3 or 0)
    Speed += (LiveModifiers:FindFirstChild("PlayerFaster") and 6 or 0)
    Speed += (LiveModifiers:FindFirstChild("PlayerFastest") and 20 or 0)
    Speed -= (LiveModifiers:FindFirstChild("PlayerSlow") and 3 or 0)
    Speed -= (LiveModifiers:FindFirstChild("PlayerSlowHealth") and Functions.GetInjuriesSpeed() or 0)
    if Functions.IsCrouching() then
        if LiveModifiers:FindFirstChild("PlayerCrouchSlow") then Speed -= 8
        elseif LiveModifiers:FindFirstChild("PlayerSlow") then Speed -= 8
        else Speed -= 5 end
    end
    return Speed
end

Functions.GetMousePosition = function()
    if Library.IsMobile then
        return Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    end
    local MouseLocation = Services.UserInputService:GetMouseLocation()
    return Vector2.new(MouseLocation.X, MouseLocation.Y)
end

Functions.FormatOxygen = function(Oxygen)
    return "Oxygen: " .. (math.floor(Oxygen * 10) / 10) .. "%"
end

Functions.IsHidePersistent = function()
    return Floor == "Mines" or Floor == "Ripple" or Floor == "Party" or LiveModifiers:FindFirstChild("HideLevel2") ~= nil
end

Functions.GetPlayerFromMouse = function(TargetPart, MaxDistance)
    local Closest
    local ClosestDistance = math.huge
    for _, Player in Services.Players:GetPlayers() do
        local Char = Player.Character
        if Char then
            local Target = Char:FindFirstChild(TargetPart)
            if Target then
                local Result = Camera:WorldToViewportPoint(Target.Position)
                local ScreenPos = Vector2.new(Result.X, Result.Y)
                local Distance = (Functions.GetMousePosition() - ScreenPos).Magnitude
                if Player.Name ~= LocalPlayer.Name and Distance < ClosestDistance and Distance < MaxDistance then
                    Closest = Target
                    ClosestDistance = Distance
                end
            end
        end
    end
    return Closest
end

local EntityDistances = {
    ["RushMoving"]    = 85,
    ["Scribbles"]     = 100,
    ["BashMoving"]    = 150,
    ["DronesStampede"] = 100,
    ["AmbushMoving"]  = 150,
    ["A60"]           = 125,
    ["A120"]          = 85,
    ["GlitchRush"]    = 90,
    ["GlitchAmbush"]  = 175,
    ["BackdoorRush"]  = 85,
    ["CustomEntity"]  = 85,
}

Functions.GetNearestEntity = function(CheckDisabled, List, UseRaycasting)
    local Nearest = { Distance = math.huge, Object = nil }
    for _, Entity in Objects.Entities do
        if not Entity or not Entity:IsA("Model") or not Entity:IsDescendantOf(Services.Workspace) then continue end
        if not EntityDistances[Entity.Name] or not Entity.PrimaryPart then continue end
        local EntityData = Entities[Entity.Name]
        if not EntityData then continue end
        if List and List[EntityData.Alias] then continue end
        local Distance = LocalPlayer:DistanceFromCharacter(Entity.PrimaryPart.Position)
        if Distance < EntityDistances[Entity.Name] and Distance < Nearest.Distance then
            if not CheckDisabled or Entity:GetAttribute("Inactive") ~= true then
                Nearest.Distance = Distance
                Nearest.Object = Entity
            end
        end
    end
    return Nearest.Object
end

Functions.GetNearestFigure = function()
    local Nearest = { Distance = math.huge, Object = nil }
    local FigureNames = { FigureRig = true, FigureRagdoll = true, Figure = true }
    for _, Object in Objects.Entities do
        if Object:IsA("Model") and Object.PrimaryPart and FigureNames[Object.Name] then
            local Distance = LocalPlayer:DistanceFromCharacter(Object.PrimaryPart.Position)
            if Distance < Nearest.Distance and Distance < 25 then
                Nearest.Distance = Distance
                Nearest.Object = Object
            end
        end
    end
    return Nearest.Object
end

Functions.GetNearestHidingSpot = function()
    local Nearest = { Distance = math.huge, Object = nil }
    local LastHideSpot = Character:FindFirstChild("LastHideSpot")

    local function IsHidingSpotName(Name)
        if typeof(Name) ~= "string" then return false end
        return string.find(string.lower(Name), "hidingspot") or string.find(string.lower(Name), "hiding_spot")
    end

    local function GetHidePrompt(Object)
        if not Object then return nil end
        local Prompt = Object:FindFirstChild("HidePrompt") or Object:FindFirstChild("HidingPrompt")
        if Prompt then return Prompt end
        for _, Child in Object:GetDescendants() do
            if (Child:IsA("ProximityPrompt") or Child:IsA("InteractPrompt"))
                and (Child.Name == "HidePrompt" or Child.Name == "HidingPrompt" or IsHidingSpotName(Child.Name)) then
                return Child
            end
        end
        if IsHidingSpotName(Object.Name) or IsHidingSpotName(Object.Parent and Object.Parent.Name) then
            return Object:FindFirstChild("HidePrompt") or Object:FindFirstChild("HidingPrompt")
        end
        return nil
    end

    local function TryObject(Object)
        if not Object or not Object:IsDescendantOf(Services.Workspace) then return end
        if not Object.PrimaryPart and not Object:FindFirstChildOfClass("BasePart") then return end
        local Prompt = GetHidePrompt(Object)
        if not Prompt then return end
        local PrimaryPart = Object.PrimaryPart or Object:FindFirstChildOfClass("BasePart")
        if not PrimaryPart then return end
        local Distance = LocalPlayer:DistanceFromCharacter(PrimaryPart.Position)
        if Distance < Prompt.MaxActivationDistance and Distance < Nearest.Distance then
            local Persistent = Functions.IsHidePersistent()
            if not Persistent or (LastHideSpot and LastHideSpot.Value ~= Object) or not LastHideSpot then
                Nearest.Distance = Distance
                Nearest.Object = Object
            end
        end
    end

    for _, Object in Objects.HidingSpots do TryObject(Object) end
    return Nearest.Object
end

Functions.GetNearestTurnNode = function()
    local Nearest = { Distance = math.huge, Object = nil }
    for _, Node in Objects.SeekNodes do
        local Distance = LocalPlayer:DistanceFromCharacter(Node.Position)
        if Distance < Options.AutoSteerMinecartTurnDistance.Value and Distance < Nearest.Distance then
            Nearest.Distance = Distance
            Nearest.Object = Node
        end
    end
    return Nearest.Object
end

Functions.GetNearestDuckBoard = function()
    local Nearest = { Distance = math.huge, Object = nil }
    for _, Board in Objects.SeekDuckBoards do
        if Board.PrimaryPart then
            local Distance = LocalPlayer:DistanceFromCharacter(Board.PrimaryPart.Position)
            if Distance < Options.AutoSteerMinecartDuckDistance.Value and Distance < Nearest.Distance then
                Nearest.Distance = Distance
                Nearest.Object = Board
            end
        end
    end
    return Nearest.Object
end

Functions.GetCurrentAnchor = function()
    local AnchorCode = Globals.MainUI.AnchorHintFrame.AnchorCode.Text
    for _, Anchor in Objects.Objectives do
        if Anchor.Name == "MinesAnchor" and Anchor:FindFirstChild("Sign") then
            if Anchor.Sign.TextLabel.Text == AnchorCode then
                return Anchor
            end
        end
    end
end

Functions.GetMinecart = function()
    return Camera:FindFirstChild("MinecartRig") ~= nil
end

Functions.HasItem = function(Name, OnlyCharacter)
    if not OnlyCharacter and LocalPlayer.Backpack:FindFirstChild(Name) then
        return LocalPlayer.Backpack:FindFirstChild(Name)
    elseif Character:FindFirstChild(Name) then
        return Character:FindFirstChild(Name)
    end
end

Functions.GetFlyVelocity = function()
    if Humanoid.MoveDirection == Vector3.zero then
        return Humanoid.MoveDirection
    end
    local LookFlat = Vector3.new(Camera.CFrame.LookVector.X, 0, Camera.CFrame.LookVector.Z)
    local FlatFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + LookFlat)
    local Velocity = (Camera.CFrame * CFrame.new(FlatFrame:VectorToObjectSpace(Humanoid.MoveDirection))).Position - Camera.CFrame.Position
    if Velocity == Vector3.zero then return Velocity end
    return Velocity.Unit
end

-- ════════════════════════════════════════════════════════════════
-- ESP FUNCTIONS
-- ════════════════════════════════════════════════════════════════
Globals.PromptContainer = Instance.new("Folder")
Globals.PromptContainer.Name = "PromptContainer"
Globals.PromptContainer.Parent = GetHiddenContainer()

local ESPBlacklist = {}

Functions.AddESP = function(ESPOptions, RoomBased)
    local Object = ESPOptions.Object
    if table.find(ESPBlacklist, Object) then return end

    if RoomBased then
        local CurrentRoom = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
        local ObjectRoom = tonumber(Object:GetAttribute("ParentRoom"))
        if ObjectRoom == CurrentRoom or (table.find(Objects.Doors, Object) and ObjectRoom == CurrentRoom + 1) then
            RushHub.ESPLibrary:AddESP(ESPOptions)
        end

        local RoomConnection = LocalPlayer:GetAttributeChangedSignal("CurrentRoom"):Connect(function()
            if RushHub.ESPLibrary.ColorTable[Object] then
                ESPOptions.Color = RushHub.ESPLibrary.ColorTable[Object]
            end
            local NewCurrentRoom = tonumber(LocalPlayer:GetAttribute("CurrentRoom"))
            local ObjRoom = tonumber(Object:GetAttribute("ParentRoom"))
            if ObjRoom == NewCurrentRoom or (table.find(Objects.Doors, Object) and ObjRoom == NewCurrentRoom + 1) then
                RushHub.ESPLibrary:AddESP(ESPOptions)
            else
                RushHub.ESPLibrary:RemoveESP(Object)
            end
        end)

        table.insert(Connections, RoomConnection)
        ESPConnections[Object] = RoomConnection

        Object.Destroying:Once(function()
            RoomConnection:Disconnect()
            if RushHub then RushHub.ESPLibrary:RemoveESP(Object) end
            local Pos = table.find(Connections, RoomConnection)
            if Pos then table.remove(Connections, Pos) end
        end)
    else
        RushHub.ESPLibrary:AddESP(ESPOptions)
    end
end

Functions.RemoveESP = function(Object)
    local Conn = ESPConnections[Object]
    if Conn then
        Conn:Disconnect()
        ESPConnections[Object] = nil
        local Pos = table.find(Connections, Conn)
        if Pos then table.remove(Connections, Pos) end
    end
    RushHub.ESPLibrary:RemoveESP(Object)
end

Functions.BlacklistESP = function(Object)
    table.insert(ESPBlacklist, Object)
end

Functions.GetDoorNumber = function(Object)
    local DoorNumber = tonumber(Object.Parent.Name) or tonumber(Object.Parent.Parent.Name)
    if DoorNumber then DoorNumber = DoorNumber + 1 end
    if Floor == "Mines" then DoorNumber = DoorNumber + 100 end
    if Floor == "Backdoor" then DoorNumber = DoorNumber - 50 end
    return tostring(DoorNumber)
end

Functions.GetLibraryCode = function()
    local Paper = Character:FindFirstChild("LibraryHintPaper")
        or Character:FindFirstChild("LibraryHintPaperHard")
        or LocalPlayer.Backpack:FindFirstChild("LibraryHintPaper")
        or LocalPlayer.Backpack:FindFirstChild("LibraryHintPaperHard")

    if Paper and Paper:FindFirstChild("UI") then
        local Code = {}
        local CodeLength = Floor == "Fools" and 10 or 5
        for I = 1, CodeLength do Code[I] = "_" end

        local HintChildren = LocalPlayer.PlayerGui.PermUI.Hints:GetChildren()
        local UIChildren = Paper.UI:GetChildren()

        for _, Hint in HintChildren do
            for _, UIChild in UIChildren do
                if Hint:IsA("ImageLabel") and UIChild:IsA("ImageLabel")
                    and Hint.ImageRectOffset == UIChild.ImageRectOffset
                    and Code[tonumber(UIChild.Name)] then
                    Code[tonumber(UIChild.Name)] = Hint.TextLabel.Text
                end
            end
        end
        return table.concat(Code)
    end
    return Floor == "Fools" and "__________" or "_____"
end

Globals.UsedRandomCodes = {}
Functions.GetRandomCode = function()
    local CodeTemplate = Functions.GetLibraryCode()
    if not CodeTemplate then return nil end
    local NewCode
    local Tries = 0
    repeat
        NewCode = CodeTemplate:gsub("_", function() return tostring(math.random(0, 9)) end)
        Tries = Tries + 1
    until not Globals.UsedRandomCodes[NewCode] or Tries >= 10
    Globals.UsedRandomCodes[NewCode] = true
    return NewCode
end

-- ════════════════════════════════════════════════════════════════
-- WINDOW & TABS CREATION
-- ════════════════════════════════════════════════════════════════
local Window = Library:CreateWindow({
    Title = "ZRHUB",
    Footer = "Doors",
    Icon = "rbxthumb://type=Asset&id=129949624640047&w=150&h=150",
    NotifySide = "Right",
    ShowCustomCursor = false,
    AutoShow = true,
    Center = true,
    TabPadding = 3,
    MenuFadeTime = 0,
    CornerRadius = 6,
})
-- ════════════════════════════════════════════════════════════════
-- (icon is set on the window)
-- ════════════════════════════════════════════════════════════════
RushHub.Interface.ApplyInfoTab(Window)

local Tabs = {}
Tabs.General  = Window:AddTab("Player", "user")
Tabs.Visuals  = Window:AddTab("Visuals", "eye")
Tabs.Exploits = Window:AddTab("Exploits", "shield")
Tabs.Floors   = Window:AddTab("Floors", "layers")
Tabs.Archives = Window:AddTab("Archives", "library")
Tabs.Stairwell = setmetatable({}, { __index = function() return function() end end })

-- groupboxes are made here first so the layout (order / sides / names) is ZRHUB's own
local ZR_Boxes = {}
do
    local T = Tabs
    local B = ZR_Boxes
    -- Player
    B.Self_Automation   = T.General:AddLeftGroupbox("Auto Actions", "bot")
    B.General_Character = T.General:AddLeftGroupbox("Movement", "move")
    B.Debug             = T.General:AddLeftGroupbox("Debug", "bug")
    B.General_Self      = T.General:AddRightGroupbox("Character", "user")
    B.General_AntiLag   = T.General:AddRightGroupbox("Performance", "gauge")
    B.Self_Misc         = T.General:AddRightGroupbox("Extras", "sparkles")
    -- Visuals
    B.Visuals_ESP       = T.Visuals:AddLeftTabbox("ESP")
    B.Visuals_LeftTab   = T.Visuals:AddLeftTabbox("World")
    B.Visuals_RightTab  = T.Visuals:AddRightTabbox("Entity Alerts")
    -- Exploits
    B.Exploits_Remove      = T.Exploits:AddLeftGroupbox("Removals", "trash-2")
    B.Exploits_Audio       = T.Exploits:AddLeftGroupbox("Sounds", "volume-2")
    B.Exploits_Bypass      = T.Exploits:AddRightGroupbox("Solvers", "key")
    B.Exploits_BypassRight = T.Exploits:AddRightGroupbox("Bypasses", "shield-off")
    -- Floors
    B.Floors_Automation = T.Floors:AddLeftGroupbox("Auto Floors", "repeat")
    B.Floors_Completion = T.Floors:AddLeftGroupbox("Completion", "flag")
    B.Floors_Farming    = T.Floors:AddRightGroupbox("Farming", "coins")
    B.Floors_Bypass     = T.Floors:AddRightGroupbox("Floor Bypass", "shield-off")
    B.Floors_Visuals    = T.Floors:AddRightGroupbox("Floor Visuals", "eye")
    -- Archives
    B.Archives_Misc         = T.Archives:AddLeftGroupbox("Anti / Exploits", "shield")
    B.Archives_Bypasses     = T.Archives:AddRightGroupbox("Bypasses", "key")
    B.Archives_Experimental = T.Archives:AddRightGroupbox("Experimental", "flask-conical")
end

-- ════════════════════════════════════════════════════════════════
-- GENERAL TAB — CHARACTER GROUPBOX
-- ════════════════════════════════════════════════════════════════
Groupboxes.General_Character = ZR_Boxes.General_Character
Groupboxes.General_Character:AddSlider("SpeedBoostSlider", {
    Text = "Speed Boost", Min = 0, Max = 100, Default = 0, Rounding = 0, Compact = true
})
Groupboxes.General_Character:AddToggle("SpeedBoostToggle", {
    Text = "Enable Speed Boost", Default = false, Tooltip = "Increases your walkspeed by the specified amount."
})
Groupboxes.General_Character:AddToggle("FlyToggle", {
    Text = "Fly", Default = false, Tooltip = "Allows you to freely fly around the map."
})
Toggles.FlyToggle:AddKeyPicker("FlyKeybind", {
    Text = "Fly", Default = "F", Mode = "Toggle", SyncToggleState = true
})
Groupboxes.General_Character:AddSlider("FlySpeed", {
    Text = "Fly Speed", Min = 0, Max = 115, Default = 20, Rounding = 0, Compact = true
})
Groupboxes.General_Character:AddDivider()
Groupboxes.General_Character:AddToggle("NoclipToggle", {
    Text = "Noclip", Default = false, Tooltip = "Allows your character to pass through solid objects."
})
Groupboxes.General_Character:AddToggle("RemoveClosetDelay", {
    Text = "Remove Closet Delay", Default = false,
    Tooltip = "Removes the short window where you can't exit out of a closet after the animation finishes."
})
Groupboxes.General_Character:AddToggle("RemoveAcceleration", {
    Text = "Remove Acceleration", Default = false, Tooltip = "Prevents your character from sliding while moving."
})

local CustomPhysics

Options.SpeedBoostSlider:OnChanged(function(Value)
    if RemotesFolder:FindFirstChild("Crouch") then
        RemotesFolder.Crouch:FireServer(Value and true or Functions.IsCrouching(), true)
    end
end)

Toggles.NoclipToggle:AddKeyPicker("NoclipKeybind", {
    Text = "Noclip", Default = "N", Mode = "Toggle", SyncToggleState = true
})
Toggles.RemoveAcceleration:OnChanged(function(Value)
    for Index, Old in PartProperties do
        Index.CustomPhysicalProperties = Value and CustomPhysics or Old
    end
end)

Groupboxes.General_Character:AddDivider()
Groupboxes.General_Character:AddToggle("EnableCharacterJump", {
    Text = "Enable Jumping", Default = false, Tooltip = "Allows your character to jump."
})
Groupboxes.General_Character:AddToggle("EnableCharacterSlide", {
    Text = "Enable Sliding", Default = false, Tooltip = "Allows your character to slide."
})
Groupboxes.General_Character:AddToggle("InfiniteJumps", {
    Text = "Infinite Jumps", Default = false, Tooltip = "Allows you to jump while in the air."
})

local OldJump = false
local OldSlide = false

Toggles.SpeedBoostToggle:OnChanged(function(Value)
    if Humanoid then
        Humanoid.WalkSpeed = Functions.GetCurrentSpeed() + (Value and Options.SpeedBoostSlider.Value or 0)
    end
end)
Toggles.EnableCharacterJump:OnChanged(function(Value)
    if Character then Character:SetAttribute("CanJump", Value and true or OldJump) end
end)
Toggles.EnableCharacterSlide:OnChanged(function(Value)
    if Character then Character:SetAttribute("CanSlide", Value and true or OldSlide) end
end)

-- ════════════════════════════════════════════════════════════════
-- GENERAL TAB — SELF GROUPBOX
-- ════════════════════════════════════════════════════════════════
Groupboxes.General_Self = ZR_Boxes.General_Self
Groupboxes.General_Self:AddToggle("DoorReachToggle", {
    Text = "Door Reach", Default = false, Tooltip = "Allows you to open doors from further away."
})
Groupboxes.General_Self:AddToggle("DisableIdleKick", {
    Text = "Disable Idle Kick", Default = false, Tooltip = "Prevents the kick from being idle for 20 minutes."
})
Toggles.DisableIdleKick:OnChanged(function(Value)
    if Functions.CheckCompatability({"getconnections"}) then
        for _, Conn in RushHub.Environment.getconnections(LocalPlayer.Idled) do
            if Value then Conn:Disable() else Conn:Enable() end
        end
    end
end)
LocalPlayer.Idled:Connect(function()
    if Toggles.DisableIdleKick.Value then
        Services.VirtualUser:CaptureController()
        Services.VirtualUser:ClickButton2(Vector2.new())
    end
end)

Groupboxes.General_Self:AddDivider()
Groupboxes.General_Self:AddSlider("PromptReachSlider", {
    Text = "Prompt Reach Multiplier", Min = 1, Max = 2, Default = 1, Rounding = 1, Compact = true
})
Groupboxes.General_Self:AddToggle("InstantPrompts", {
    Text = "Instant Prompts", Default = false, Tooltip = "Allows you to trigger all prompts instantly."
})
Groupboxes.General_Self:AddToggle("PromptClip", {
    Text = "Prompt Clip", Default = false, Tooltip = "Allows you to interact with prompts through walls."
})

Options.PromptReachSlider:OnChanged(function(Value)
    for _, Prompt in Objects.Prompts do
        Prompt.MaxActivationDistance = Prompt:GetAttribute("MaxActivationDistance_Old") * Value
    end
end)
Toggles.InstantPrompts:OnChanged(function(Value)
    for _, Prompt in Objects.Prompts do
        Prompt.HoldDuration = Value and 0 or Prompt:GetAttribute("HoldDuration_Old")
    end
end)
Toggles.PromptClip:OnChanged(function(Value)
    for _, Prompt in Objects.Prompts do
        Prompt.RequiresLineOfSight = Value and false or Prompt:GetAttribute("RequiresLineOfSight_Old")
    end
end)

-- ════════════════════════════════════════════════════════════════
-- GENERAL TAB — AUTOMATION GROUPBOX
-- ════════════════════════════════════════════════════════════════
Groupboxes.Self_Automation = ZR_Boxes.Self_Automation
Groupboxes.Self_Automation:AddToggle("AutoBreakerBox", {
    Text = "Auto Breaker Box", Default = false, Tooltip = "Automatically solves the breaker box."
})
Groupboxes.Self_Automation:AddToggle("AutoSolveAnchors", {
    Text = "Auto Solve Anchors", Default = false,
    Tooltip = "Automatically enters the correct code into anchors when you are near them."
})
Toggles.AutoBreakerBox:OnChanged(function(Value)
    if Value and CurrentRooms:FindFirstChild("ElevatorBreaker", true) then
        if not Globals.BreakerBoxInteracted then
            if not Globals.BreakerBoxNotified then
                Functions.Notify({ Title = "Interact with the breaker box.", Body = "It will be automatically solved." })
                Globals.BreakerBoxInteracted = true
            end
        else
            RemotesFolder.EBF:FireServer()
        end
    end
end)

Groupboxes.Self_Automation:AddToggle("AutoHeartbeatMinigame", {
    Text = "Auto Heartbeat Minigame", Default = false, Tooltip = "Prevents the 'Figure' minigame from ever failing.",
    Disabled = not Functions.CheckCompatability({"hookmetamethod", "newcclosure", "getnamecallmethod"}),
    DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Self_Automation:AddDivider()
Groupboxes.Self_Automation:AddToggle("AutoUnlockPadlockToggle", {
    Text = "Auto Unlock Padlock", Default = false, Tooltip = "Automatically enters the code into the library padlock."
})
Groupboxes.Self_Automation:AddSlider("AutoUnlockPadlockSlider", {
    Text = "Unlock Distance", Min = 1, Max = 50, Default = 10, Rounding = 0, Compact = true
})
Groupboxes.Self_Automation:AddToggle("AutoLibraryGuessCode", {
    Text = "Guess Library Code", Default = false,
    Tooltip = "Attempts to guess the library code, but collecting some books is also necessary."
})
Groupboxes.Self_Automation:AddDivider()
Groupboxes.Self_Automation:AddToggle("AutoInteractToggle", {
    Text = "Auto Interact", Default = false, Tooltip = "Automatically triggers nearby prompts."
})
Toggles.AutoInteractToggle:AddKeyPicker("AutoInteractKeybind", {
    Text = "Auto Interact", Default = "R",
    Mode = Library.IsMobile and "Toggle" or "Hold", SyncToggleState = true
})
Groupboxes.Self_Automation:AddDropdown("AutoInteractIgnoreList", {
    Text = "Ignore List",
    Values = { "Glitch Fragments", "Jeff Items", "Dropped Items", "Currency", "Minecarts", "Locks" },
    Default = { "Glitch Fragments", "Jeff Items", "Dropped Items" },
    Multi = true, AllowNull = true
})
Groupboxes.Self_Automation:AddDivider()
Groupboxes.Self_Automation:AddToggle("AutoClosetToggle", {
    Text = "Auto Closet", Default = false,
    Tooltip = "Automatically hides in a nearby closet when an entity is near."
})
Toggles.AutoClosetToggle:AddKeyPicker("AutoClosetKeybind", {
    Text = "Auto Closet", Default = "Q", Mode = "Toggle", SyncToggleState = true
})
Groupboxes.Self_Automation:AddDropdown("AutoClosetEntityList", {
    Text = "Ignore List",
    Values = { "Rush", "Ambush", "Blitz", "DronesStampede", "Scribbles", "A-60", "A-120", "AR0xMBUSH", "RNIUSHCG==" },
    Multi = true, AllowNull = true
})
Groupboxes.Self_Automation:AddToggle("SpectateEntityToggle", {
    Text = "Spectate Entity", Default = false, Tooltip = "Spectates the entity while auto hiding."
})
Groupboxes.Self_Automation:AddDropdown("SpecateEntityMode", {
    Values = {"Player to Entity", "Entity to Player"}, Default = 1, AllowNull = true
})

-- ════════════════════════════════════════════════════════════════
-- GENERAL TAB — MISCELLANEOUS GROUPBOX
-- ════════════════════════════════════════════════════════════════
Groupboxes.Self_Misc = ZR_Boxes.Self_Misc
Groupboxes.Self_Misc:AddButton({
    Text = "Play Again", Tooltip = "Makes you join a new run, click again to cancel.", DoubleClick = true,
    Func = function() RemotesFolder.PlayAgain:FireServer() end
})
Groupboxes.Self_Misc:AddButton({
    Text = "Return to Lobby", Tooltip = "Makes you teleport back to the lobby.", DoubleClick = true,
    Func = function() RemotesFolder.Lobby:FireServer() end
})
Groupboxes.Self_Misc:AddButton({
    Text = "Revive",
    Tooltip = "Makes you revive, if you have a revive and haven't already revived in this run.",
    DoubleClick = true,
    Func = function() RemotesFolder.Revive:FireServer() end
})
Groupboxes.Self_Misc:AddButton({
    Text = "Reset Character",
    Tooltip = "Kills your character on the server.",
    DoubleClick = true,
    Func = function()
        Globals.SelfKilled = true
        if Functions.CheckCompatability({"replicatesignal"}) then
            RushHub.Environment.replicatesignal(LocalPlayer.Kill)
        else
            if RemotesFolder:FindFirstChild("Underwater") then
                RemotesFolder.Underwater:FireServer(true)
            else
                Humanoid.Health = 0
            end
        end
    end
})

Groupboxes.Debug = ZR_Boxes.Debug
Groupboxes.Debug:AddButton({
    Text = "Void", Tooltip = "Teleports your character to Y -120.",
    Func = function()
        if not Character then return end
        local Pivot = Character:GetPivot()
        for _ = 1, 22 do
            Character:PivotTo(Pivot + Vector3.new(0, -120 - Pivot.Position.Y, 0))
        end
    end
})
Groupboxes.Debug:AddButton({
    Text = "Exit Closet", Tooltip = "Exits the current closet.",
    Func = function()
        if RemotesFolder and RemotesFolder:FindFirstChild("CamLock") then
            RemotesFolder.CamLock:FireServer()
        end
    end
})
-- ════════════════════════════════════════════════════════════════
-- PART 3: Exploits Tab, Anti-Lag, Archives, Visuals Start
-- ════════════════════════════════════════════════════════════════

-- ════════════════════════════════════════════════════════════════
-- EXPLOITS TAB — BYPASS / SOLVE
-- ════════════════════════════════════════════════════════════════
Groupboxes.Exploits_Bypass = ZR_Boxes.Exploits_Bypass

Groupboxes.Exploits_Bypass:AddToggle("BypassGiggle",         { Text = "Bypass Giggle",           Default = false, Tooltip = "Prevents 'Giggle' from attacking you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassDupe",           { Text = "Bypass Dupe",             Default = false, Tooltip = "Prevents you from open 'Dupe' fake doors." })
Groupboxes.Exploits_Bypass:AddToggle("BypassEyes",           { Text = "Bypass Eyes",             Default = false, Tooltip = "Prevents 'Eyes' from hurting you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassLookman",        { Text = "Bypass Lookman",          Default = false, Tooltip = "Prevents 'Lookman' from hurting you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassGloombatEggs",   { Text = "Bypass Gloombat Eggs",    Default = false, Tooltip = "Prevents taking damage from stepping on 'Gloombat' eggs." })
Groupboxes.Exploits_Bypass:AddToggle("BypassSeekObstructions", { Text = "Bypass Seek Obstructions", Default = false, Tooltip = "Prevents obstacles in the 'Seek' chase from harming you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassVacuum",         { Text = "Bypass Vacuum",           Default = false, Tooltip = "Prevents you from falling into 'Vacuum' fake doors." })
Groupboxes.Exploits_Bypass:AddToggle("BypassKillbricks",     { Text = "Bypass Killbricks",       Default = false, Tooltip = "Prevents 'Lava' from hurting you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassSeekingWall",    { Text = "Bypass Seeking Wall",     Default = false, Tooltip = "Prevents 'ScaryWall' from hurting you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassSnare",          { Text = "Bypass Snare",            Default = false, Tooltip = "Prevents 'Snare' from trapping you." })
Groupboxes.Exploits_Bypass:AddToggle("BypassBanana",         { Text = "Bypass Banana",           Default = false, Tooltip = "Prevents 'Banana Peel' from slipping you up (sometimes doesn't work)." })
Groupboxes.Exploits_Bypass:AddToggle("BypassJeff",           { Text = "Bypass Jeff",             Default = false, Tooltip = "Prevents 'Jeff the Killer' from stabbing you (sometimes doesn't work)." })

Toggles.BypassGiggle:OnChanged(function(Value)
    for _, Object in Objects.Entities do
        if Object.Name == "GiggleCeiling" then
            Object:WaitForChild("Hitbox").CanTouch = not Value
        end
    end
end)
Toggles.BypassDupe:OnChanged(function(Value)
    for _, Object in Objects.Entities do
        if Object.Name == "DoorFake" or Object.Name == "FakeDoor" then
            Object:WaitForChild("Hidden").CanTouch = not Value
            if Object:FindFirstChild("Lock") then
                Object.Lock.UnlockPrompt.Enabled = not Value
            end
        end
    end
end)
Toggles.BypassEyes:OnChanged(function(Value)
    if Value and Globals.IsEyes then
        if Floor == "Fools" or Floor == "OldHotel" then
            RemotesFolder.MotorReplication:FireServer(0, (Globals.SpoofOffset == 200 and 65 or -65), 0, false)
        else
            RemotesFolder.MotorReplication:FireServer(-650)
        end
    end
end)
Toggles.BypassLookman:OnChanged(function(Value)
    if Value and Globals.IsLookman then
        if Floor == "Fools" or Floor == "OldHotel" then
            RemotesFolder.MotorReplication:FireServer(0, (Globals.SpoofOffset == 200 and 65 or -65), 0, false)
        else
            RemotesFolder.MotorReplication:FireServer(-650)
        end
    end
end)
Toggles.BypassGloombatEggs:OnChanged(function(Value)
    for _, Object in Objects.Entities do
        for _, Part in Object:GetDescendants() do
            if Part:IsA("BasePart") then Part.CanTouch = not Value end
        end
    end
end)
Toggles.BypassSeekObstructions:OnChanged(function(Value)
    for _, Object in Objects.SeekObstructions do
        Object.CanTouch = not Value
        if Object.Name == "SeekFloodline" then Object.CanCollide = Value end
    end
    for _, Object in Objects.SeekBridges do
        Object.CanCollide = Value
        Object.Transparency = Value and 0 or 1
    end
end)
Toggles.BypassVacuum:OnChanged(function(Value)
    for _, Object in Objects.Entities do
        if Object.Name == "SideroomSpace" then
            Object:WaitForChild("Collision").CanCollide = Value
            Object:WaitForChild("Collision").CanTouch = not Value
        end
    end
end)
Toggles.BypassKillbricks:OnChanged(function(Value)
    for _, Object in Objects.Obstructions do
        if Object.Name == "Lava" then Object.CanTouch = not Value end
    end
end)
Toggles.BypassSeekingWall:OnChanged(function(Value)
    for _, Object in Objects.Obstructions do
        if Object.Name == "ScaryWall" then
            for _, Part in Object:GetDescendants() do
                if Part:IsA("BasePart") then
                    Part.CanTouch = not Value
                    Part.CanCollide = not Value
                end
            end
        end
    end
end)
Toggles.BypassSnare:OnChanged(function(Value)
    for _, Object in Objects.Entities do
        if Object.Name == "Snare" then
            for _, Part in Object:GetDescendants() do
                if Part:IsA("BasePart") then Part.CanTouch = not Value end
            end
        end
    end
end)
Toggles.BypassBanana:OnChanged(function(Value)
    for _, Object in Objects.Entities do
        if Object.Name == "BananaPeel" then Object.CanTouch = not Value end
    end
end)
Toggles.BypassJeff:OnChanged(function(Value)
    for _, Object in Objects.Entities do
        if Object.Name == "JeffTheKiller" then
            for _, Part in Object:GetDescendants() do
                if Part:IsA("BasePart") then
                    Part.CanCollide = not Value
                    Part.CanTouch = not Value
                end
            end
            Object:WaitForChild("Humanoid").Health = 0
        end
    end
end)

-- ════════════════════════════════════════════════════════════════
-- GENERAL TAB — ANTI-LAG GROUPBOX
-- ════════════════════════════════════════════════════════════════
Groupboxes.General_AntiLag = ZR_Boxes.General_AntiLag

Groupboxes.General_AntiLag:AddToggle("AntiLagParticles", {
    Text = "Disable Particles", Default = false, Tooltip = "Disables particle emitters locally."
})
Groupboxes.General_AntiLag:AddToggle("AntiLagTrails", {
    Text = "Disable Trails / Beams", Default = false, Tooltip = "Disables Trails and Beams locally."
})
Groupboxes.General_AntiLag:AddToggle("AntiLagLights", {
    Text = "Disable Lights", Default = false, Tooltip = "Disables PointLights, SpotLights, and SurfaceLights locally."
})
Groupboxes.General_AntiLag:AddToggle("AntiLagTextures", {
    Text = "Hide Textures", Default = false, Tooltip = "Hides Decals and Textures locally."
})
Groupboxes.General_AntiLag:AddToggle("AntiLagMaterials", {
    Text = "Reduce Materials", Default = false, Tooltip = "Changes BaseParts to SmoothPlastic locally."
})
Groupboxes.General_AntiLag:AddToggle("AntiLagEffects", {
    Text = "Disable Post Effects", Default = false, Tooltip = "Disables post-processing effects locally."
})
Groupboxes.General_AntiLag:AddToggle("AntiLagShadows", {
    Text = "Disable Shadows", Default = false, Tooltip = "Disables global lighting shadows locally."
})

local AntiLagOriginals = {
    Particles = {}, Trails = {}, Lights = {}, Textures = {},
    Materials = {}, Reflectance = {}, Effects = {},
    GlobalShadows = Services.Lighting.GlobalShadows,
}

local function ApplyAntiLagToObject(Object)
    if Object:IsA("ParticleEmitter") then
        if AntiLagOriginals.Particles[Object] == nil then
            AntiLagOriginals.Particles[Object] = Object.Enabled
        end
        Object.Enabled = Toggles.AntiLagParticles.Value and false or AntiLagOriginals.Particles[Object]
    elseif Object:IsA("Trail") or Object:IsA("Beam") then
        if AntiLagOriginals.Trails[Object] == nil then
            AntiLagOriginals.Trails[Object] = Object.Enabled
        end
        Object.Enabled = Toggles.AntiLagTrails.Value and false or AntiLagOriginals.Trails[Object]
    elseif Object:IsA("PointLight") or Object:IsA("SpotLight") or Object:IsA("SurfaceLight") then
        if AntiLagOriginals.Lights[Object] == nil then
            AntiLagOriginals.Lights[Object] = Object.Enabled
        end
        Object.Enabled = Toggles.AntiLagLights.Value and false or AntiLagOriginals.Lights[Object]
    elseif Object:IsA("Decal") or Object:IsA("Texture") then
        if AntiLagOriginals.Textures[Object] == nil then
            AntiLagOriginals.Textures[Object] = Object.Transparency
        end
        Object.Transparency = Toggles.AntiLagTextures.Value and 1 or AntiLagOriginals.Textures[Object]
    elseif Object:IsA("BasePart") then
        if AntiLagOriginals.Materials[Object] == nil then
            AntiLagOriginals.Materials[Object] = Object.Material
        end
        if AntiLagOriginals.Reflectance[Object] == nil then
            AntiLagOriginals.Reflectance[Object] = Object.Reflectance
        end
        if Toggles.AntiLagMaterials.Value then
            Object.Material = Enum.Material.SmoothPlastic
            Object.Reflectance = 0
        else
            Object.Material = AntiLagOriginals.Materials[Object]
            Object.Reflectance = AntiLagOriginals.Reflectance[Object]
        end
    elseif Object:IsA("PostEffect") then
        if AntiLagOriginals.Effects[Object] == nil then
            AntiLagOriginals.Effects[Object] = Object.Enabled
        end
        Object.Enabled = Toggles.AntiLagEffects.Value and false or AntiLagOriginals.Effects[Object]
    end
end

game.DescendantAdded:Connect(ApplyAntiLagToObject)

for _, Object in ipairs(game:GetDescendants()) do
    task.spawn(ApplyAntiLagToObject, Object)
end

Toggles.AntiLagParticles:OnChanged(function()
    for _, Object in ipairs(game:GetDescendants()) do task.spawn(ApplyAntiLagToObject, Object) end
end)
Toggles.AntiLagTrails:OnChanged(function()
    for _, Object in ipairs(game:GetDescendants()) do task.spawn(ApplyAntiLagToObject, Object) end
end)
Toggles.AntiLagLights:OnChanged(function()
    for _, Object in ipairs(game:GetDescendants()) do task.spawn(ApplyAntiLagToObject, Object) end
end)
Toggles.AntiLagTextures:OnChanged(function()
    for _, Object in ipairs(game:GetDescendants()) do task.spawn(ApplyAntiLagToObject, Object) end
end)
Toggles.AntiLagMaterials:OnChanged(function()
    for _, Object in ipairs(game:GetDescendants()) do task.spawn(ApplyAntiLagToObject, Object) end
end)
Toggles.AntiLagEffects:OnChanged(function()
    for _, Object in ipairs(game:GetDescendants()) do task.spawn(ApplyAntiLagToObject, Object) end
end)
Toggles.AntiLagShadows:OnChanged(function(Value)
    Services.Lighting.GlobalShadows = Value and false or AntiLagOriginals.GlobalShadows
end)

-- ════════════════════════════════════════════════════════════════
-- ARCHIVES TAB — EXPLOITS / ANTI
-- ════════════════════════════════════════════════════════════════
Groupboxes.Archives_Misc = ZR_Boxes.Archives_Misc
Groupboxes.Archives_Misc:AddToggle("AntiRansom", { Text = "Anti Ransom", Default = false, Tooltip = "Prevents 'Ransom' from attacking you." })
Groupboxes.Archives_Misc:AddToggle("AntiClosetTrash", { Text = "Anti Closet Trash", Default = false, Tooltip = "Prevents 'Closet Trash' from spawning." })
Groupboxes.Archives_Misc:AddToggle("ForgetMeNotSolver", { Text = "Forget Me Not Skipper", Default = false, Tooltip = "Automatically Skippes Forget Me Not doors." })
Groupboxes.Archives_Misc:AddToggle("TimeShower", { Text = "Time Shower", Default = false, Tooltip = "Shows the Archives clock time." })
Groupboxes.Archives_Misc:AddToggle("BypassDronesStampede", { Text = "Stop Time/Anti Stampede", Default = false, Tooltip = "Prevents 'The Drones Stampede' from attacking you." })

TimeShowerLabel = Instance.new("TextLabel")
TimeShowerLabel.Name = "TimeShower"
TimeShowerLabel.AnchorPoint = Vector2.new(0, 1)
TimeShowerLabel.Position = UDim2.new(0, 12, 1, -12)
TimeShowerLabel.Size = UDim2.new(0, 180, 0, 32)
TimeShowerLabel.BackgroundTransparency = 1
TimeShowerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TimeShowerLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
TimeShowerLabel.TextStrokeTransparency = 0.35
TimeShowerLabel.Font = Enum.Font.GothamBold
TimeShowerLabel.TextSize = 18
TimeShowerLabel.TextXAlignment = Enum.TextXAlignment.Left
TimeShowerLabel.Text = "Time: --:--"
TimeShowerLabel.Visible = false
TimeShowerLabel.Parent = Container

local function GetArchivesClockLabel(Room)
    local Assets = Room and Room:FindFirstChild("Assets", true)
    local Clock = Assets and Assets:FindFirstChild("ArchivesClock", true)
    local Time = Clock and Clock:FindFirstChild("Time", true)
    local TextLabel = Time and Time:FindFirstChild("TextLabel")
    if TextLabel and TextLabel:IsA("TextLabel") then return TextLabel end
    return nil
end

local function ResolveClockLabel()
    if TimeShowerSourceLabel and TimeShowerSourceLabel.Parent and TimeShowerSourceLabel:IsDescendantOf(game) then
        return TimeShowerSourceLabel
    end
    local currentRooms = workspace:FindFirstChild("CurrentRooms")
    if not currentRooms then return nil end
    local rooms = {}
    for _, room in ipairs(currentRooms:GetChildren()) do
        local num = tonumber(room.Name)
        if num then table.insert(rooms, {room = room, num = num}) end
    end
    table.sort(rooms, function(a, b) return a.num > b.num end)
    local endIndex = math.min(6, #rooms)
    for i = 1, endIndex do
        local label = GetArchivesClockLabel(rooms[i].room)
        if label then TimeShowerSourceLabel = label return label end
    end
    return nil
end

local function ResolveClockRemote()
    local label = ResolveClockLabel()
    if not label then return nil end
    local clock = label:FindFirstAncestor("ArchivesClock")
    if not clock then return nil end
    local remote = clock:FindFirstChild("LookedAtRemote", true)
    return (remote and remote:IsA("RemoteEvent")) and remote or nil
end

task.spawn(function()
    local lastCheckedRoomCount = 0
    while game:IsLoaded() do
        local currentRooms = workspace:FindFirstChild("CurrentRooms")
        if currentRooms then
            local roomCount = 0
            for _, child in ipairs(currentRooms:GetChildren()) do
                if tonumber(child.Name) then roomCount += 1 end
            end
            if roomCount > 0 and (lastCheckedRoomCount == 0 or (roomCount - lastCheckedRoomCount) >= 10) then
                ResolveClockLabel()
                lastCheckedRoomCount = roomCount
            end
        end
        task.wait(0.5)
    end
end)

local function StopTimeShower()
    TimeShowerToken += 1
    if TimeShowerConnection then
        TimeShowerConnection:Disconnect()
        TimeShowerConnection = nil
    end
    if TimeShowerLabel then
        TimeShowerLabel.Visible = false
        TimeShowerLabel.Text = "Time: --:--"
    end
end

Toggles.TimeShower:OnChanged(function(Value)
    StopTimeShower()
    if not Value then return end
    local Token = TimeShowerToken
    TimeShowerLabel.Visible = true
    TimeShowerConnection = Services.RunService.Heartbeat:Connect(function()
        if Token ~= TimeShowerToken then return end
        local TextLabel = ResolveClockLabel()
        if TextLabel then
            TimeShowerLabel.Text = "Time: " .. TextLabel.Text
        else
            TimeShowerLabel.Text = "Time: --:--"
        end
    end)
end)

Toggles.BypassDronesStampede:OnChanged(function(enabled)
    if BypassDronesStampedeConnection then
        task.cancel(BypassDronesStampedeConnection)
        BypassDronesStampedeConnection = nil
    end
    if not enabled then return end
    BypassDronesStampedeConnection = task.spawn(function()
        while Toggles.BypassDronesStampede.Value do
            local remote = ResolveClockRemote()
            if remote then remote:FireServer() end
            task.wait(1)
        end
    end)
end)

-- ════════════════════════════════════════════════════════════════
-- ARCHIVES TAB — BYPASSES GROUPBOX
-- ════════════════════════════════════════════════════════════════
Groupboxes.Archives_Bypasses = ZR_Boxes.Archives_Bypasses
Groupboxes.Archives_Bypasses:AddToggle("BypassWater", { Text = "Bypass Electric Water", Default = false, Tooltip = "Prevents electric water from hurting you." })
Groupboxes.Archives_Bypasses:AddToggle("BypassAlma", { Text = "Bypass Alma", Default = false, Tooltip = "Prevents 'Alma' from spawning." })
Groupboxes.Archives_Bypasses:AddToggle("BypassDrones", { Text = "Bypass Drones", Default = false, Tooltip = "Prevents 'Drones' from attacking you." })
Groupboxes.Archives_Bypasses:AddToggle("AntiScribbles", { Text = "Bypass Scribbles", Default = false, Tooltip = "Prevents 'Scribbles' from attacking you." })

Groupboxes.Archives_Experimental = ZR_Boxes.Archives_Experimental

Toggles.AntiClosetTrash:OnChanged(function(Value)
    if AntiClosetTrash_Connection then
        AntiClosetTrash_Connection:Disconnect()
        AntiClosetTrash_Connection = nil
    end
    if not Value then return end
    AntiClosetTrash_Connection = workspace.ChildAdded:Connect(function(Child)
        if not Toggles.AntiClosetTrash.Value then return end
        local Name = Child.Name
        if (Name:sub(1, 6) == "Binder" or Name:sub(1, 4) == "Shoe" or Name:sub(1, 5) == "Shelf") then
            Child:Destroy()
        end
    end)
end)

Toggles.AntiRansom:OnChanged(function(Value)
    if AntiRansom_Connection then
        AntiRansom_Connection:Disconnect()
        AntiRansom_Connection = nil
    end
    if not Value then return end
    AntiRansom_Connection = workspace.ChildAdded:Connect(function(Child)
        if Child.Name == "Ransom" and Toggles.AntiRansom.Value then
            Child:Destroy()
        end
    end)
end)

Toggles.ForgetMeNotSolver:OnChanged(function(Value)
    if ForgetMeNotConnection then
        ForgetMeNotConnection:Disconnect()
        ForgetMeNotConnection = nil
    end
    ForgetMeNotRunning = false
    ForgetMeNotProcessing = {}
    ForgetMeNotNotified = {}
    if not Value then return end
    ForgetMeNotRunning = true

    local function GetCharacter()
        return game.Players.LocalPlayer.Character or game.Players.LocalPlayer.CharacterAdded:Wait()
    end

    local function GetNextRoom(Number)
        while ForgetMeNotRunning do
            for RoomNumber = Number + 1, Number + 5 do
                local NextRoom = workspace.CurrentRooms:FindFirstChild(tostring(RoomNumber))
                if NextRoom then return NextRoom end
            end
            task.wait(0.1)
        end
        return nil
    end

    local function FireLookAts(Room)
        for i = 1, 6 do
            local Obj = Room:FindFirstChild(tostring(i))
            if Obj then
                local LookAt = Obj:FindFirstChild("LookAt")
                if LookAt then
                    pcall(function() LookAt:FireServer() end)
                end
            end
        end
    end

    local function Run(Room)
        if not ForgetMeNotRunning or ForgetMeNotProcessing[Room] then return end
        ForgetMeNotProcessing[Room] = true
        task.wait(2)
        if not ForgetMeNotRunning or not Room.Parent then ForgetMeNotProcessing[Room] = nil return end
        if not Room:FindFirstChild("ForgetMeNotVineDoors", true) then ForgetMeNotProcessing[Room] = nil return end
        FireLookAts(Room)

        local NextRoom = GetNextRoom(tonumber(Room.Name))
        if not NextRoom then ForgetMeNotProcessing[Room] = nil return end
        local Door = NextRoom:FindFirstChild("Door")
        if not Door then ForgetMeNotProcessing[Room] = nil return end
        if Door:GetAttribute("Opened") == true then ForgetMeNotProcessing[Room] = nil return end

        if not Room:FindFirstChild(game.Players.LocalPlayer.Name, true) then
            if not ForgetMeNotNotified[Room] then
                ForgetMeNotNotified[Room] = true
                Functions.Notify({Title = "Please Enter The First ForgetMeNot Door"})
            end
            repeat task.wait() until Room:FindFirstChild(game.Players.LocalPlayer.Name, true) or not ForgetMeNotRunning or not Room.Parent
            if not ForgetMeNotRunning or not Room.Parent then ForgetMeNotProcessing[Room] = nil return end
        end

        if not ForgetMeNotRunning or Door:GetAttribute("Opened") == true then ForgetMeNotProcessing[Room] = nil return end

        local Hidden = Door:WaitForChild("Hidden", 10)
        if not Hidden or not ForgetMeNotRunning or Door:GetAttribute("Opened") == true then ForgetMeNotProcessing[Room] = nil return end

        task.wait(3)
        if not ForgetMeNotRunning or not NextRoom.Parent or Door:GetAttribute("Opened") == true then ForgetMeNotProcessing[Room] = nil return end

        while ForgetMeNotRunning and NextRoom.Parent and Door:GetAttribute("Opened") ~= true do
            local Character = GetCharacter()
            if Character then
                if Hidden:IsA("BasePart") then Character:PivotTo(Hidden.CFrame)
                elseif Hidden:IsA("Model") then Character:PivotTo(Hidden:GetPivot()) end
            end
            pcall(function() Door.ClientOpen:Fire() end)
            pcall(function() Door.ClientOpen:FireServer() end)
            task.wait()
        end

        if ForgetMeNotRunning and Door:GetAttribute("Opened") == true then
            local Character = GetCharacter()
            if Character then
                for _ = 1, 4 do Character:PivotTo(CFrame.new(0, -120, 0)) end
                Functions.Notify({Title = "Spam Void In Debug If Stuck In ForgetMeNot"})
            end
            ForgetMeNotNotified[Room] = nil
        end
        ForgetMeNotProcessing[Room] = nil
    end

    local function CheckRooms()
        local LatestRoomNumber = tonumber(LatestRoom.Value) or 0
        local FirstRoomNumber = math.max(0, LatestRoomNumber - 4)
        for RoomNumber = FirstRoomNumber, LatestRoomNumber do
            if not ForgetMeNotRunning then return end
            local Room = workspace.CurrentRooms:FindFirstChild(tostring(RoomNumber))
            if Room and not ForgetMeNotProcessing[Room] then task.spawn(Run, Room) end
        end
    end

    ForgetMeNotConnection = workspace.CurrentRooms.ChildAdded:Connect(function(Room)
        if not tonumber(Room.Name) then return end
        task.spawn(function()
            task.wait(2)
            if ForgetMeNotRunning and Room.Parent then task.spawn(Run, Room) end
        end)
    end)

    task.spawn(function()
        while ForgetMeNotRunning do CheckRooms() task.wait(2) end
    end)
    CheckRooms()
end)

Toggles.BypassWater:OnChanged(function(Value)
    Functions.Notify({Title = "PositionSpoof Will Break This!."})
    if WaterBypassConnection then
        WaterBypassConnection:Disconnect()
        WaterBypassConnection = nil
    end
    if Value then
        local function ProcessWaterBypassRoom(WaterBypassRoom)
            if not tonumber(WaterBypassRoom.Name) then return end
            task.wait(3)
            local WaterBypassWater = WaterBypassRoom:FindFirstChild("Water")
            if not WaterBypassWater or WaterParts[WaterBypassWater] then return end

            local WaterBypassPart = Instance.new("Part")
            WaterBypassPart.Name = "WaterBypass"
            WaterBypassPart.Anchored = true
            WaterBypassPart.CanCollide = true
            WaterBypassPart.CanTouch = false
            WaterBypassPart.CanQuery = false
            WaterBypassPart.Transparency = 0.25
            WaterBypassPart.Color = Color3.fromRGB(0, 150, 255)
            WaterBypassPart.Material = Enum.Material.ForceField

            if WaterBypassWater:IsA("BasePart") then
                WaterBypassPart.Size = WaterBypassWater.Size + Vector3.new(0, 0.5, 0)
                WaterBypassPart.CFrame = WaterBypassWater.CFrame * CFrame.new(0, 0.25, 0)
            elseif WaterBypassWater:IsA("Model") then
                local WaterBypassCFrame, WaterBypassSize = WaterBypassWater:GetBoundingBox()
                WaterBypassPart.Size = WaterBypassSize + Vector3.new(0, 0.5, 0)
                WaterBypassPart.CFrame = WaterBypassCFrame * CFrame.new(0, 0.25, 0)
            else
                WaterBypassPart.Size = Vector3.new(10, 1.5, 10)
                WaterBypassPart.CFrame = WaterBypassWater:GetPivot() * CFrame.new(0, 0.25, 0)
            end

            if WaterBypassPart.Size.Y > 3 then
                WaterBypassPart:Destroy()
                Functions.Notify({Title = "Water Bypass removed: Softlock."})
                return
            end

            WaterBypassPart.Parent = WaterBypassRoom
            WaterParts[WaterBypassWater] = WaterBypassPart
        end

        local WaterBypassLatestRoomNumber = tonumber(LatestRoom.Value) or 0
        for WaterBypassRoomNumber = math.max(0, WaterBypassLatestRoomNumber - 4), WaterBypassLatestRoomNumber do
            local WaterBypassRoom = workspace.CurrentRooms:FindFirstChild(tostring(WaterBypassRoomNumber))
            if WaterBypassRoom then task.spawn(ProcessWaterBypassRoom, WaterBypassRoom) end
        end

        WaterBypassConnection = workspace.CurrentRooms.ChildAdded:Connect(function(WaterBypassRoom)
            task.spawn(ProcessWaterBypassRoom, WaterBypassRoom)
        end)
    else
        for _, WaterBypassPart in pairs(WaterParts) do
            if WaterBypassPart then WaterBypassPart:Destroy() end
        end
        table.clear(WaterParts)
    end
end)

Toggles.BypassAlma:OnChanged(function(Value)
    if AlmaConnection then
        AlmaConnection:Disconnect()
        AlmaConnection = nil
    end
    if Value then
        for _, child in ipairs(workspace:GetChildren()) do
            if child.Name == "Alma" then child:Destroy() end
        end
        AlmaConnection = workspace.ChildAdded:Connect(function(child)
            if child.Name == "Alma" then child:Destroy() end
        end)
    end
end)

Toggles.AntiScribbles:OnChanged(function(Value)
    if AntiScribbles_Connection then
        AntiScribbles_Connection:Disconnect()
        AntiScribbles_Connection = nil
    end
    if not Value then return end
    AntiScribbles_Connection = workspace.ChildAdded:Connect(function(Child)
        if Child.Name == "Scribbles" and Toggles.AntiScribbles.Value then
            local ExploitSribbleWarning = Child:FindFirstChild("IfYoureExploitingDeleteThis")
            if ExploitSribbleWarning then ExploitSribbleWarning:Destroy() end
        end
    end)
end)

Toggles.BypassDrones:OnChanged(function(Value)
    local RS = game:GetService("ReplicatedStorage")
    local function ProcessDrones(drones)
        local WalkedInto = drones:FindFirstChild("WalkedInto") or drones:WaitForChild("WalkedInto", 3)
        if WalkedInto and not DroneWalkedIntoParents[WalkedInto] then
            DroneWalkedIntoParents[WalkedInto] = drones
            WalkedInto.Parent = RS
        end
    end
    if Value then
        for _, child in ipairs(workspace:GetChildren()) do
            if child.Name == "Drones" then ProcessDrones(child) end
        end
        if DroneConnection then DroneConnection:Disconnect() end
        DroneConnection = workspace.ChildAdded:Connect(function(child)
            if child.name == "Drones" then ProcessDrones(child) end
        end)
    else
        for WalkedInto, originalParent in pairs(DroneWalkedIntoParents) do
            if WalkedInto and WalkedInto.Parent and originalParent and originalParent.Parent then
                WalkedInto.Parent = originalParent
            end
        end
        table.clear(DroneWalkedIntoParents)
        if DroneConnection then DroneConnection:Disconnect() DroneConnection = nil end
    end
end)

-- ════════════════════════════════════════════════════════════════
-- EXPLOITS TAB — BYPASS RIGHT GROUPBOX
-- ════════════════════════════════════════════════════════════════
Groupboxes.Exploits_BypassRight = ZR_Boxes.Exploits_BypassRight
Groupboxes.Exploits_BypassRight:AddToggle("DisableAnticheat", {
    Text = "Anticheat Bypass", Default = false,
    Tooltip = "Completely disables the anticheat, after interacting with a ladder."
})
Groupboxes.Exploits_BypassRight:AddToggle("VelocityManipulationToggle", {
    Text = "Velocity Manipulation", Default = false,
    Tooltip = "Moves your character forward slowly, mitigating the game's anti-noclip."
})
Toggles.DisableAnticheat:OnChanged(function(Value)
    if Globals.AnticheatDisabled == true and not Value then
        RemotesFolder.ClimbLadder:FireServer()
        Globals.AnticheatDisabled = false
    end
end)
Toggles.VelocityManipulationToggle:AddKeyPicker("VelocityManipulationKeybind", {
    Text = "Velocity Manipulation", Default = "V",
    Mode = Library.IsMobile and "Toggle" or "Hold", SyncToggleState = true
})
Groupboxes.Exploits_BypassRight:AddDropdown("VelocityManipulationMode", {
    Values = {"Velocity", "Pivot"}, Text = "Manipulation Method", Default = 1,
})

Groupboxes.Exploits_BypassRight:AddDivider()
Groupboxes.Exploits_BypassRight:AddToggle("InfiniteItemsToggle", {
    Text = "Infinite Items", Default = false,
    Tooltip = "Allows certain items to be used without draining their uses.",
    Disabled = not Functions.CheckCompatability({"fireproximityprompt"}),
    DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Exploits_BypassRight:AddDropdown("InfiniteItemsList", {
    Text = "Item List",
    Values = { "Lockpicks", "Skeleton Key", "Shears", "Multitool" },
    Multi = true, AllowNull = true,
    Disabled = not Functions.CheckCompatability({"fireproximityprompt"}),
    DisabledTooltip = Globals.IncompatibleMessage
})

Groupboxes.Exploits_BypassRight:AddToggle("InfCrucifix", {
    Text = "Infinite Crucifix", Default = false,
    Tooltip = "Risky! You can die or lose the Crucifix. Recommended to have low ping and stable fps.",
})

local InfCrucifixDropTable = {
    RushMoving   = 54,
    AmbushMoving = 67,
    A60          = 70,
    GlitchRush   = 120,
    GlitchAmbush = 155,
    A120         = 75,
}

Toggles.InfCrucifix:OnChanged(function(Value)
    local InfCrucifixRaycastParams = RaycastParams.new()
    InfCrucifixRaycastParams.FilterType = Enum.RaycastFilterType.Blacklist

    local InfCrucifixConnection
    InfCrucifixConnection = RunService.RenderStepped:Connect(function()
        if not Toggles.InfCrucifix.Value then
            if InfCrucifixConnection then InfCrucifixConnection:Disconnect() end
            return
        end
        local InfCrucifixCharacter = game.Players.LocalPlayer
        if not InfCrucifixCharacter then return end
        local InfCrucifixCollision = InfCrucifixCharacter:FindFirstChild("CollisionPart")
        if not InfCrucifixCollision then return end
        InfCrucifixRaycastParams.FilterDescendantsInstances = {InfCrucifixCharacter}

        for _, InfCrucifixEntity in ipairs(Services.Workspace:GetChildren()) do
            local InfCrucifixMaxDistance = InfCrucifixDropTable[InfCrucifixEntity.Name]
            if not InfCrucifixMaxDistance or not InfCrucifixEntity.PrimaryPart then continue end
            InfCrucifixEntity.PrimaryPart.CanCollide = true
            InfCrucifixEntity.PrimaryPart.CanQuery = true

            local InfCrucifixOrigin = InfCrucifixCollision.Position
            local InfCrucifixDirection = InfCrucifixEntity.PrimaryPart.Position - InfCrucifixOrigin
            local InfCrucifixRayResult = Services.Workspace:Raycast(InfCrucifixOrigin, InfCrucifixDirection, InfCrucifixRaycastParams)
            if not InfCrucifixRayResult or not InfCrucifixRayResult.Instance:IsDescendantOf(InfCrucifixEntity) then continue end

            local InfCrucifixDistance = (InfCrucifixCollision.Position - InfCrucifixEntity.PrimaryPart.Position).Magnitude
            if InfCrucifixDistance >= InfCrucifixMaxDistance then continue end

            local InfCrucifixTool = InfCrucifixCharacter:FindFirstChildOfClass("Tool")
            if not InfCrucifixTool or InfCrucifixTool.Name ~= "Crucifix" then continue end

            task.spawn(function()
                Services.ReplicatedStorage.RemotesFolder.DropItem:FireServer(InfCrucifixTool)
                task.wait(0.54)
                local InfCrucifixDrops = Services.Workspace:FindFirstChild("Drops")
                if not InfCrucifixDrops then return end
                local InfCrucifixDropped = InfCrucifixDrops:FindFirstChild("Crucifix")
                if not InfCrucifixDropped then return end
                local InfCrucifixPrompt = InfCrucifixDropped:FindFirstChildOfClass("ProximityPrompt")
                if InfCrucifixPrompt then
                    RushHub.Environment.fireproximityprompt(InfCrucifixPrompt)
                end
            end)
            task.wait(0.6)
        end
    end)
end)

Groupboxes.Exploits_BypassRight:AddDivider()
Groupboxes.Exploits_BypassRight:AddToggle("PositionSpoof", {
    Text = "Position Spoof", Default = false,
    Tooltip = "Makes your character appear underground on the server, protecting you from rush-like entities."
})
Groupboxes.Exploits_BypassRight:AddToggle("CrouchSpoof", {
    Text = "Crouch Spoof", Default = false, Tooltip = "Makes the game think you are always crouching."
})
Toggles.PositionSpoof:OnChanged(function(Value)
    if Floor ~= "Fools" and Floor ~= "OldHotel" then
        if Value then
            RootPart.CFrame = RootPart.CFrame * CFrame.new(0, -2.346, 0)
            Humanoid.HipHeight = 0.05
            RemotesFolder.Crouch:FireServer(true, true)
        else
            RootPart.CFrame = RootPart.CFrame * CFrame.new(0, 2.346, 0)
            Humanoid.HipHeight = 2.396
        end
    end
end)
Toggles.PositionSpoof:AddKeyPicker("PositionSpoof", {
    Text = "Position Spoof", Default = "B", Mode = "Toggle", SyncToggleState = true
})
Toggles.CrouchSpoof:OnChanged(function(Value)
    if RemotesFolder:FindFirstChild("Crouch") then
        RemotesFolder.Crouch:FireServer(Value and true or Functions.IsCrouching(), true)
    end
end)

-- ════════════════════════════════════════════════════════════════
-- EXPLOITS TAB — REMOVE GROUPBOX
-- ════════════════════════════════════════════════════════════════
Groupboxes.Exploits_Remove = ZR_Boxes.Exploits_Remove
Groupboxes.Exploits_Remove:AddToggle("RemoveScreech", { Text = "Remove Screech",  Default = false, Tooltip = "Prevents 'Screech' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveHalt",    { Text = "Remove Halt",     Default = false, Tooltip = "Prevents 'Halt' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveA90",     { Text = "Remove A-90",     Default = false, Tooltip = "Prevents 'A-90' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveDread",   { Text = "Remove Dread",    Default = false, Tooltip = "Prevents 'Dread' from spawning." })
Groupboxes.Exploits_Remove:AddToggle("RemoveSurge", { Text = "Remove Surge", Default = false, Tooltip = "Prevents 'Surge' from spawning."})
Groupboxes.Exploits_Remove:AddDivider()
Groupboxes.Exploits_Remove:AddToggle("NoScreechDamage", { Text = "No Screech Damage", Default = false, Tooltip = "Prevents 'Screech' from hurting you." })
Groupboxes.Exploits_Remove:AddToggle("NoHaltDamage",    { Text = "No Halt Damage",    Default = false, Tooltip = "Prevents 'Halt' from hurting you." })
Groupboxes.Exploits_Remove:AddToggle("NoA90Damage",     { Text = "No A-90 Damage",    Default = false, Tooltip = "Prevents 'A-90' from hurting you." })
Groupboxes.Exploits_Remove:AddToggle("NoSurgeDamage",   { Text = "No Surge Damage",   Default = false, Tooltip = "Prevents 'Surge' from hurting you." })

Toggles.NoScreechDamage:OnChanged(function(Value)
    if Value then
        FakeEvents.Screech.Parent = RemotesFolder
        FakeEvents.Screech_Real.Parent = nil
    else
        FakeEvents.Screech_Real.Parent = RemotesFolder
        FakeEvents.Screech.Parent = nil
    end
end)
Toggles.NoHaltDamage:OnChanged(function(Value)
    if Value then
        FakeEvents.Shade.Parent = RemotesFolder
        FakeEvents.Shade_Real.Parent = nil
    else
        FakeEvents.Shade_Real.Parent = RemotesFolder
        FakeEvents.Shade.Parent = nil
    end
end)
Toggles.NoA90Damage:OnChanged(function(Value)
    if RemotesFolder:FindFirstChild("A90") then
        if Value then
            FakeEvents.A90.Parent = RemotesFolder
            FakeEvents.A90_Real.Parent = nil
        else
            FakeEvents.A90_Real.Parent = RemotesFolder
            FakeEvents.A90.Parent = nil
        end
    end
end)
Toggles.NoSurgeDamage:OnChanged(function(Value)
    if RemotesFolder:FindFirstChild("SurgeRemote") then
        if Value then
            FakeEvents.Surge.Parent = RemotesFolder
            FakeEvents.Surge_Real.Parent = nil
        else
            FakeEvents.Surge_Real.Parent = RemotesFolder
            FakeEvents.Surge.Parent = nil
        end
    end
end)

local Modules = {}

Toggles.RemoveScreech:OnChanged(function(Value)
    if Value then
        task.spawn(function()
            while Toggles.RemoveScreech.Value do
                local Camera = workspace:FindFirstChild("Camera")
                if Camera then
                    local Screech = Camera:FindFirstChild("Screech")
                    if Screech then Screech:Destroy() end
                end
                task.wait()
            end
        end)
    end
end)
Toggles.RemoveHalt:OnChanged(function(Value)
    Modules.Shade.Name = Value and "Shade_Disabled" or "Shade"
end)
Toggles.RemoveA90:OnChanged(function(Value)
    if Modules.A90 then Modules.A90.Name = Value and "A90_Disabled" or "A90" end
end)
Toggles.RemoveDread:OnChanged(function(Value)
    if Modules.Dread then Modules.Dread.Name = Value and "Dread_Disabled" or "Dread" end
end)
Toggles.RemoveSurge:OnChanged(function(Value)
    if Globals.SurgeFrame then
        Globals.SurgeFrame.Name = (Value and "SurgeVignette_Disabled" or "SurgeVignette")
    end
end)

-- ════════════════════════════════════════════════════════════════
-- EXPLOITS TAB — AUDIO GROUPBOX
-- ════════════════════════════════════════════════════════════════
Groupboxes.Exploits_Audio = ZR_Boxes.Exploits_Audio
Globals.JamMuffle = Services.SoundService:WaitForChild("Main"):FindFirstChild("Jamming") or Instance.new("EqualizerSoundEffect")

Groupboxes.Exploits_Audio:AddToggle("RemoveFootstepSounds",    { Text = "Remove Footstep Sounds",    Default = false, Tooltip = "Removes the sounds when walking." })
Groupboxes.Exploits_Audio:AddToggle("RemoveJamminMusic",       { Text = "Remove Jammin Music",       Default = false, Tooltip = "Removes the music and muffle effect from the 'Jammin' modifier." })
Groupboxes.Exploits_Audio:AddToggle("RemoveInteractingSounds", { Text = "Remove Interacting Sounds", Default = false, Tooltip = "Removes the sounds when interacting with proximity prompts." })

Toggles.RemoveJamminMusic:OnChanged(function(Value)
    local Jam = Globals.MainUI.Initiator.Main_Game.Health:FindFirstChild("Jam")
    if Jam then
        Jam.Volume = Value and 0 or 0.45
        Globals.JamMuffle.Enabled = LiveModifiers:FindFirstChild("Jammin") and not Value or false
    end
end)
Toggles.RemoveInteractingSounds:OnChanged(function(Value)
    local PS = Globals.MainUI.Initiator.Main_Game.PromptService
    PS.Triggered.Volume   = Value and 0 or 0.04
    PS.Holding.Volume     = Value and 0 or 0.1
    PS.Notification.Volume = Value and 0 or 0.03
    Globals.MainUI.Initiator.Main_Game.Reminder.Caption.Volume = Value and 0 or 0.1
end)

-- ════════════════════════════════════════════════════════════════
-- VISUALS TAB — CAMERA / EFFECTS
-- ════════════════════════════════════════════════════════════════
Groupboxes.Visuals_LeftTab = ZR_Boxes.Visuals_LeftTab
Groupboxes.Visuals_Camera = Groupboxes.Visuals_LeftTab:AddTab("Camera")
Groupboxes.Visuals_Camera:AddToggle("AmbientToggle", { Text = "Ambient", Default = false, Tooltip = "Changes the lighting color to the specified value." })
Groupboxes.Visuals_Camera:AddSlider("FieldOfView", { Text = "Field of View", Min = 1, Max = 120, Default = 70, Rounding = 0 })
Groupboxes.Visuals_Camera:AddToggle("FOVToggle", { Text = "Custom FOV", Default = false, Tooltip = "Only applies the Field of View slider when enabled." })
Toggles.FOVToggle:AddKeyPicker("FovToggle", {Text = "Custom Fov", Default = "O", Mode = "Toggle", SyncToggleState = true})
Groupboxes.Visuals_Camera:AddDivider()
Groupboxes.Visuals_Camera:AddToggle("RemoveCameraShake", {
    Text = "Remove Camera Shake", Default = false, Tooltip = "Prevents the camera from shaking.",
    Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Visuals_Camera:AddToggle("RemoveCameraBobbing", {
    Text = "Remove Camera Bobbing", Default = false, Tooltip = "Prevents the camera from bobbing when moving.",
    Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Visuals_Camera:AddToggle("RemoveCutscenes", { Text = "Remove Cutscenes", Default = false, Tooltip = "Removes all non-necessary cutscenes." })
Groupboxes.Visuals_Camera:AddToggle("RemoveCameraFog", { Text = "Remove Fog", Default = false, Tooltip = "Removes all fog effects from the camera." })
Groupboxes.Visuals_Camera:AddDivider()
Groupboxes.Visuals_Camera:AddToggle("ThirdPersonToggle", { Text = "Third Person", Default = false, Tooltip = "Zooms out your camera, allowing you to see your character from behind." })
Toggles.ThirdPersonToggle:AddKeyPicker("ThirdPersonKeybind", { Text = "Third Person", Default = "T", Mode = "Toggle", SyncToggleState = true })
Groupboxes.Visuals_Camera:AddSlider("ThirdPersonOffsetX", { Text = "X Offset", Min = -10, Max = 10, Default = 1.5, Rounding = 1, Compact = true })
Groupboxes.Visuals_Camera:AddSlider("ThirdPersonOffsetY", { Text = "Y Offset", Min = -10, Max = 10, Default = 1,   Rounding = 1, Compact = true })
Groupboxes.Visuals_Camera:AddSlider("ThirdPersonOffsetZ", { Text = "Z Offset", Min = -10, Max = 10, Default = 5,   Rounding = 1, Compact = true })
Groupboxes.Visuals_Camera:AddToggle("ThirdPersonWallCheck", { Text = "Wall Check", Default = false, Tooltip = "Prevents third person from going through walls." })
Groupboxes.Visuals_Camera:AddDivider()
Groupboxes.Visuals_Camera:AddToggle("ViewmodelOffsetToggle", {
    Text = "Viewmodel Offset", Default = false, Tooltip = "Changes the offset of your viewmodel while holding an item.",
    Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Visuals_Camera:AddSlider("ViewmodelOffsetX", { Text = "X Offset", Min = -10, Max = 10, Default = 0, Rounding = 1, Compact = true, Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage })
Groupboxes.Visuals_Camera:AddSlider("ViewmodelOffsetY", { Text = "Y Offset", Min = -10, Max = 10, Default = 0, Rounding = 1, Compact = true, Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage })
Groupboxes.Visuals_Camera:AddSlider("ViewmodelOffsetZ", { Text = "Z Offset", Min = -10, Max = 10, Default = 0, Rounding = 1, Compact = true, Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage })

Toggles.AmbientToggle:AddColorPicker("AmbientColor", { Text = "Ambient", Default = Color3.fromRGB(255, 255, 255), Transparency = 0 })
Toggles.AmbientToggle:OnChanged(function(Value)
    local OldAmbient = CurrentRooms:FindFirstChild(tostring(LocalPlayer:GetAttribute("CurrentRoom"))):GetAttribute("Ambient")
    Services.TweenService:Create(Services.Lighting, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {
        Ambient = Value and Options.AmbientColor.Value or OldAmbient
    }):Play()
end)

local Main_Game
local ClientModules

Toggles.RemoveCameraBobbing:OnChanged(function(Value)
    if Main_Game then Main_Game.spring.Speed = Value and 9e9 or 8 end
end)
Toggles.RemoveCameraFog:OnChanged(function(Value)
    Services.Lighting.FogEnd = Value and 10000000 or Globals.OldFog
    for _, Object in Globals.FogInstances do
        Object.Density = Value and 0 or Object:GetAttribute("Density_Old")
    end
end)
Toggles.RemoveCutscenes:OnChanged(function(Value)
    local Cutscenes = Globals.MainUI.Initiator.Main_Game.RemoteListener.Cutscenes
    for _, Object in pairs(Cutscenes:GetChildren()) do
        if table.find(CutsceneNames, Object.Name) and Object:IsA("ModuleScript") or table.find(CutsceneNames, Object:GetAttribute("OriginalName")) and Object:IsA("ModuleScript") then
            Object.Name = (Value and Object.Name .. "_Disabled" or Object:GetAttribute("OriginalName"))
        end
    end
    for _, Object in pairs(FloorReplicated:GetChildren()) do
        if table.find(CutsceneNames, Object.Name) and Object:IsA("ModuleScript") or table.find(CutsceneNames, Object:GetAttribute("OriginalName")) and Object:IsA("ModuleScript") then
            Object.Name = (Value and Object.Name .. "_Disabled" or Object:GetAttribute("OriginalName"))
        end
    end
end)

-- ════════════════════════════════════════════════════════════════
-- VISUALS TAB — EFFECTS
-- ════════════════════════════════════════════════════════════════
Groupboxes.Visuals_Effects = Groupboxes.Visuals_LeftTab:AddTab("Effects")
Groupboxes.Visuals_Effects:AddToggle("TransparentHidingSpotsToggle", { Text = "Transparent Hiding Spots", Default = false, Tooltip = "Makes a hiding spot transparent when you enter it." })
Groupboxes.Visuals_Effects:AddSlider("TransparentHidingSpotsSlider", { Text = "Transparency", Min = 0, Max = 1, Default = 0.5, Rounding = 2, Compact = true })

local function ApplyHidingTransparency(Value, SliderValue)
    for _, Object in Objects.HidingSpots do
        local IsHiding = false
        for _, Child in Object:GetDescendants() do
            if Child.Name == "HiddenPlayer" and Child.Value == Character then
                IsHiding = true break
            end
        end
        for _, Part in Object:GetDescendants() do
            if Part:IsA("BasePart") and Part:GetAttribute("Transparency_Old") then
                Services.TweenService:Create(Part, TweenInfo.new(0.25, Enum.EasingStyle.Linear), {
                    Transparency = (Value and IsHiding) and SliderValue or Part:GetAttribute("Transparency_Old")
                }):Play()
            end
        end
    end
end

Toggles.TransparentHidingSpotsToggle:OnChanged(function(Value)
    ApplyHidingTransparency(Value, Options.TransparentHidingSpotsSlider.Value)
end)
Options.TransparentHidingSpotsSlider:OnChanged(function(Value)
    ApplyHidingTransparency(Toggles.TransparentHidingSpotsToggle.Value, Value)
end)

Groupboxes.Visuals_Effects:AddDivider()
Groupboxes.Visuals_Effects:AddToggle("DisableGlitchJumpscare",   { Text = "Disable Glitch Jumpscare",   Default = false, Tooltip = "Disables the jumpscare from 'Glitch'" })
Groupboxes.Visuals_Effects:AddToggle("DisableTimothyJumpscare",  { Text = "Disable Timothy Jumpscare",  Default = false, Tooltip = "Disables the jumpscare from 'Timothy'" })
Groupboxes.Visuals_Effects:AddToggle("DisableVoidJumpscare",     { Text = "Disable Void Jumpscare",     Default = false, Tooltip = "Disables the jumpscare from 'Void'" })
Groupboxes.Visuals_Effects:AddDivider()
Groupboxes.Visuals_Effects:AddToggle("DisableHideVignette",      { Text = "Disable Hide Vignette",      Default = false, Tooltip = "Disables the hiding screen effect." })
Groupboxes.Visuals_Effects:AddToggle("DisableFiredampEffect",    { Text = "Disable Firedamp Effect",    Default = false, Tooltip = "Disables the firedamp screen effect." })
Groupboxes.Visuals_Effects:AddToggle("DisableEntityJumpscares",  { Text = "Disable Entity Jumpscares",  Default = false, Tooltip = "Disables jumpscares from entities like Rush and Ambush." })

Toggles.DisableGlitchJumpscare:OnChanged(function(Value)
    Modules.Glitch.Name = Value and "Glitch_Disabled" or "Glitch"
end)
Toggles.DisableTimothyJumpscare:OnChanged(function(Value)
    Modules.SpiderJumpscare.Name = Value and "SpiderJumpscare_Disabled" or "SpiderJumpscare"
end)
Toggles.DisableVoidJumpscare:OnChanged(function(Value)
    if Modules.Void then Modules.Void.Name = Value and "Void_Disabled" or "Void" end
end)
Toggles.DisableHideVignette:OnChanged(function(Value)
    local Vignette = Globals.MainUI:FindFirstChild("HideVignette") or Globals.MainUI.MainFrame:FindFirstChild("HideVignette")
    if Vignette then Vignette.Image = Value and "Disabled" or "rbxassetid://6100076320" end
end)
Toggles.DisableFiredampEffect:OnChanged(function(Value)
    for _, Object in CurrentRooms:GetChildren() do
        if Value then
            Object:SetAttribute("Firedamp", false)
            for _, FiredampObj in Camera:GetChildren() do
                if FiredampObj.Name == "LiveFiredamp" then FiredampObj:Destroy() end
            end
        else
            Object:SetAttribute("Firedamp", Object:GetAttribute("Firedamp_Old"))
        end
    end
    local Old = LocalPlayer:GetAttribute("CurrentRoom")
    LocalPlayer:SetAttribute("CurrentRoom", 0)
    task.wait()
    LocalPlayer:SetAttribute("CurrentRoom", Old)
end)
Toggles.DisableEntityJumpscares:OnChanged(function(Value)
    local Jumpscares = Globals.MainUI.Initiator.Main_Game.RemoteListener:FindFirstChild("Jumpscares")
        or Globals.MainUI.Initiator.Main_Game.RemoteListener:FindFirstChild("Jumpscares_Disabled")
    if Jumpscares then
        Jumpscares.Name = Value and "Jumpscares_Disabled" or "Jumpscares"
        for _, Object in Objects.JumpscareModules do
            Object.Name = Value and (Object:GetAttribute("OriginalName") .. "_Disabled") or Object:GetAttribute("OriginalName")
        end
    end
end)
-- ════════════════════════════════════════════════════════════════
-- PART 4: Visuals ESP/Entities, Floors Tab, Main Handlers Start
-- ════════════════════════════════════════════════════════════════

-- ════════════════════════════════════════════════════════════════
-- VISUALS TAB — ENTITIES / SETTINGS
-- ════════════════════════════════════════════════════════════════
Groupboxes.Visuals_RightTab         = ZR_Boxes.Visuals_RightTab
Groupboxes.Visuals_Entities         = Groupboxes.Visuals_RightTab:AddTab("Entities")
Groupboxes.Visuals_EntitySettings   = Groupboxes.Visuals_RightTab:AddTab("Alert Settings")

Groupboxes.Visuals_Entities:AddDropdown("EntityList", {
    Text = "Entity List",
    Values = { "Rush","Bash","Scribbles","Teller","DronesStampede","Ambush","Eyes","Halt","Blitz","Lookman","Gloombat Swarm","A-60","A-120","Sally","Jeff the Killer","Groundskeeper","Monument","AR0xMBUSH","RNIUSHCG==" },
    Multi = true, AllowNull = true
})
Groupboxes.Visuals_Entities:AddToggle("NotifyEntities",    { Text = "Notify Entities",    Default = false, Tooltip = "Sends a notification when an entity spawns." })
Groupboxes.Visuals_Entities:AddDivider()

local ItemsToNotify = {}
for Index, Name in pairs(ItemNames) do
    if not table.find(ItemsToNotify, Name) then table.insert(ItemsToNotify, Name) end
end
table.sort(ItemsToNotify)

Groupboxes.Visuals_Entities:AddDropdown("NotifyItemList", {
    Text = "Item List", Values = ItemsToNotify, Multi = true, AllowNull = true
})
Groupboxes.Visuals_Entities:AddToggle("NotifyItemsToggle",          { Text = "Notify Items",    Default = false, Tooltip = "Sends a notification when an item spawns." })
Groupboxes.Visuals_Entities:AddToggle("NotifyItemsShowDistance",    { Text = "Show Distance",    Default = false, Tooltip = "Shows how far away the item is in the notification." })
Groupboxes.Visuals_Entities:AddDivider()
Groupboxes.Visuals_Entities:AddToggle("NotifyLibraryCode", { Text = "Notify Library Code", Default = false, Tooltip = "Automatically solves the code for the library padlock." })
Groupboxes.Visuals_Entities:AddToggle("NotifyOxygen",      { Text = "Notify Oxygen Level", Default = false, Tooltip = "Shows how much oxygen you have remaining." })
Groupboxes.Visuals_Entities:AddToggle("NotifyHasteTime",   { Text = "Notify Haste Time",   Default = false, Tooltip = "Shows how much time you have remaining before 'Haste' spawns." })

Globals.LibraryCodeFound = false
Toggles.NotifyLibraryCode:OnChanged(function(Value)
    if Value then
        local Code = Functions.GetLibraryCode()
        if Code and not Code:find("_") and not Globals.LibraryCodeFound and CurrentRooms:FindFirstChild("50") then
            local Lock = Services.Workspace:FindFirstChild("Padlock", true)
            Functions.Notify({ Title = "Padlock code found!", Body = "The code is: '" .. Code .. "'", Time = Toggles.NotifyKeepNotifications.Value and Lock or 15 })
            Globals.LibraryCodeFound = true
        end
    end
end)

Groupboxes.Visuals_EntitySettings:AddToggle("EntityChatToggle", { Text = "Notify Chat", Default = false, Tooltip = "Sends a message in the chat when an entity spawns." })
Groupboxes.Visuals_EntitySettings:AddInput("EntityChatMessage", { Text = "Message", Default = "spawned!", Numeric = false, Placeholder = "Message" })
Groupboxes.Visuals_EntitySettings:AddDivider()
Groupboxes.Visuals_EntitySettings:AddDropdown("NotifyStyle", { Text = "Notify Style", Values = { "ZRHUB", "Doors", "STX", "Library" }, Default = 1 })
Groupboxes.Visuals_EntitySettings:AddSlider("NotifySoundVolume", { Text = "Sound Volume", Min = 0, Max = 10, Default = 3, Rounding = 1 })
Groupboxes.Visuals_EntitySettings:AddToggle("NotifyPlaySound", { Text = "Play Sound", Default = true, Tooltip = "Makes notifications play an alert sound." })
Groupboxes.Visuals_EntitySettings:AddToggle("NotifyKeepNotifications", { Text = "Keep Notifications", Default = false, Tooltip = "Certain notifications will stay on screen until they are no longer needed." })
Groupboxes.Visuals_EntitySettings:AddButton({ Text = "Test Notification", DoubleClick = false, Tooltip = "Sends a test notification.", Func = function()
    Functions.Notify({Title = "This is a test."})
end})

-- ════════════════════════════════════════════════════════════════
-- VISUALS TAB — ESP / SETTINGS
-- ════════════════════════════════════════════════════════════════
Groupboxes.Visuals_ESP          = ZR_Boxes.Visuals_ESP
Groupboxes.Visuals_ESP_Toggles  = Groupboxes.Visuals_ESP:AddTab("ESP")
Groupboxes.Visuals_ESP_Settings = Groupboxes.Visuals_ESP:AddTab("Style")

Groupboxes.Visuals_ESP_Toggles:AddToggle("ObjectiveESPToggle", { Text = "Objectives", Default = false, Tooltip = "Highlights all objects required to progress." })
Toggles.ObjectiveESPToggle:AddColorPicker("ObjectiveESPColor", { Text = "Objectives", Default = Color3.fromRGB(255, 255, 255), Transparency = 0 })

local ObjectiveLabels = {
    ["Cellar"] = "Cellar", ["ArchivesFihTank"] = "Fih Tank", ["KeyObtain"] = "Door Key",
    ["ElectricalKeyObtain"] = "Electrical Key", ["MinesGenerator"] = "Generator",
    ["FuseObtain"] = "Generator Fuse", ["LiveHintBook"] = "Hint Book",
    ["LiveBreakerPolePickup"] = "Fuse Breaker", ["LibraryHintPaper"] = "Hint Paper",
    ["PickupItem"] = "Hint Paper", ["CringlePresent"] = "Present",
    ["LeverForGate"] = "Gate Lever", ["MinesGateButton"] = "Gate Button",
    ["GardenGateButton"] = "Gate Button",
}

Toggles.ObjectiveESPToggle:OnChanged(function(Value)
    for _, Object in Objects.Objectives do
        if Value then
            local Label = ObjectiveLabels[Object.Name]
            if Object.Name == "TimerLever" then
                Label = "Time Lever [+" .. Object:GetAttribute("AddTime") .. "s]"
            elseif Object.Name == "MinesAnchor" then
                Label = "Anchor [" .. Object:WaitForChild("Sign").TextLabel.Text .. "]"
            elseif Object.Name == "WaterPump" then
                Functions.AddESP({ Object = Object.Wheel, Text = "Water Pump", Color = Options.ObjectiveESPColor.Value }, true)
            elseif Object.Name == "VineGuillotine" then
                Functions.AddESP({ Object = Object.Lever, Text = "Vine Lever", Color = Options.ObjectiveESPColor.Value }, true)
            end
            if Label then
                Functions.AddESP({ Object = Object, Text = Label, Color = Options.ObjectiveESPColor.Value }, true)
            end
        else
            Functions.RemoveESP(Object)
        end
    end
end)
Options.ObjectiveESPColor:OnChanged(function(Value)
    for _, Object in Objects.Objectives do RushHub.ESPLibrary:UpdateObjectColor(Object, Value) end
end)

Groupboxes.Visuals_ESP_Toggles:AddToggle("DoorESPToggle",       { Text = "Doors",        Default = false, Tooltip = "Highlights the next door." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("HidingSpotESPToggle", { Text = "Hiding Spots", Default = false, Tooltip = "Highlights places where you can hide from entities" })
Groupboxes.Visuals_ESP_Toggles:AddToggle("PlayerESPToggle",     { Text = "Players",      Default = false, Tooltip = "Highlights other players." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("ChestESPToggle",      { Text = "Chests",       Default = false, Tooltip = "Highlights objects that can contain loot." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("ItemESPToggle",       { Text = "Items",        Default = false, Tooltip = "Highlights all collectable items/consumables." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("CurrencyESPToggle",   { Text = "Currency",     Default = false, Tooltip = "Highlights all currency that spawns." })
Groupboxes.Visuals_ESP_Toggles:AddToggle("LadderESPToggle",     { Text = "Ladders",      Default = false, Tooltip = "Highlights ladders that can be used to disable the anticheat." })
Groupboxes.Visuals_ESP_Toggles:AddDivider()
Groupboxes.Visuals_ESP_Toggles:AddDropdown("EntityESPOptions", {
    Text = "Entity List",
    Values = { "Rush","Bash","Scribbles","Teller","DronesStampede","Ambush","Eyes","Dupe","Figure","Blitz","Lookman","Snare","Giggle","Gloombat Eggs","Grumble","A-60","A-120","Sally","Jeff the Killer","Groundskeeper","Mandrake Hole","Monument","Bramble","AR0xMBUSH","RNIUSHCG==" },
    Multi = true, AllowNull = true
})
Groupboxes.Visuals_ESP_Toggles:AddToggle("EntityESPToggle",     { Text = "Entities",      Default = false, Tooltip = "Highlights all entities that spawn." })

Toggles.DoorESPToggle:AddColorPicker("DoorESPColor",           { Text = "Doors",        Default = Color3.fromRGB(255, 255, 255),  Transparency = 0 })
Toggles.HidingSpotESPToggle:AddColorPicker("HidingSpotESPColor", { Text = "Hiding Spots", Default = Color3.fromRGB(255, 255, 255),  Transparency = 0 })
Toggles.PlayerESPToggle:AddColorPicker("PlayerESPColor",       { Text = "Players",      Default = Color3.fromRGB(255, 255, 255), Transparency = 0 })
Toggles.ChestESPToggle:AddColorPicker("ChestESPColor",         { Text = "Chests",       Default = Color3.fromRGB(255, 255, 255),   Transparency = 0 })
Toggles.ItemESPToggle:AddColorPicker("ItemESPColor",           { Text = "Items",        Default = Color3.fromRGB(255, 255, 255),   Transparency = 0 })
Toggles.CurrencyESPToggle:AddColorPicker("CurrencyESPColor",   { Text = "Currency",     Default = Color3.fromRGB(255, 255, 255),   Transparency = 0 })
Toggles.LadderESPToggle:AddColorPicker("LadderESPColor",       { Text = "Ladders",      Default = Color3.fromRGB(255, 255, 255), Transparency = 0 })
Toggles.EntityESPToggle:AddColorPicker("EntityESPColor",       { Text = "Entities",     Default = Color3.fromRGB(255, 0, 0),     Transparency = 0 })

local HidingSpotLabels = {
    Wardrobe = "Closet", ["Backdoor_Wardrobe"] = "Closet", Toolshed = "Closet",
    RetroWardrobe = "Closet", ["Wardrobe-FOOLS26"] = "Closet",
    Locker_Large = "Locker", Rooms_Locker = "Hiding_Spot", Rooms_Locker_Fridge = "Locker",
    Bed = "Bed", Double_Bed = "Double Bed", CircularVent = "Vent", Dumpster = "Dumpster"
}
local ChestLabels = {
    ChestBox = true, ChestBoxLocked = true, Toolbox = true, Toolbox_Locked = true,
    Chest_Vine = "Vine Chest", Toolshed_Small = "Toolshed", Locker_Small_Locked = "Locked Item Locker", MouseHole = "Mouse"
}
local EntityESPLabels = {
    JeffTheKiller = "Jeff the Killer", GiggleCeiling = "Giggle",
    Snare = "Snare", GrumbleRig = "Grumble",
    Drakobloxxer = "Drakobloxxer", Hole = "Mandrake Hole", Groundskeeper = "Groundskeeper",
    LiveEntityBramble = "Bramble", Figure = "Figure", FigureRig = "Figure", FigureRagdoll = "Figure",
    FakeDoor = "Dupe", DoorFake = "Dupe"
}
local NodeEntities = {
    Rush = true, Bash = true, Scribbles = true, DronesStampede = true, Ambush = true, Eyes = true,
    Blitz = true, Lookman = true, ["A-60"] = true, ["A-120"] = true, Sally = true,
    ["Jeff The Killer"] = true, Monument = true, ["AR0xMBUSH"] = true, ["RNIUSHCG=="] = true
}

Toggles.DoorESPToggle:OnChanged(function(Value)
    for _, Object in Objects.Doors do
        if Value then Functions.AddESP({ Object = Object, Text = "Door " .. Functions.GetDoorNumber(Object), Color = Options.DoorESPColor.Value }, true)
        else Functions.RemoveESP(Object) end
    end
end)
Options.DoorESPColor:OnChanged(function(Value)
    for _, Object in Objects.Doors do RushHub.ESPLibrary:UpdateObjectColor(Object, Value) end
end)

Toggles.HidingSpotESPToggle:OnChanged(function(Value)
    for _, Object in Objects.HidingSpots do
        local Label = HidingSpotLabels[Object.Name]
        if Value and Label then Functions.AddESP({ Object = Object, Text = Label, Color = Options.HidingSpotESPColor.Value }, true)
        elseif not Value then Functions.RemoveESP(Object) end
    end
end)
Options.HidingSpotESPColor:OnChanged(function(Value)
    for _, Object in Objects.HidingSpots do RushHub.ESPLibrary:UpdateObjectColor(Object, Value) end
end)

Toggles.PlayerESPToggle:OnChanged(function(Value)
    task.wait()
    for _, Player in Services.Players:GetPlayers() do
        if Player.Character and Player ~= LocalPlayer then
            if Value and Player:GetAttribute("Alive") == true then
                Functions.AddESP({ Object = Player.Character, Text = Player.Name, Color = Options.PlayerESPColor.Value })
            else
                Functions.RemoveESP(Player.Character)
            end
        end
    end
end)
Options.PlayerESPColor:OnChanged(function(Value)
    for _, Player in Services.Players:GetPlayers() do
        if Player.Character and Player ~= LocalPlayer then
            RushHub.ESPLibrary:UpdateObjectColor(Player.Character, Value)
        end
    end
end)

Toggles.ChestESPToggle:OnChanged(function(Value)
    for _, Object in Objects.Chests do
        if Value then
            local Label
            if Object.Name == "ChestBox" or Object.Name == "ChestBoxLocked" then
                Label = Object:GetAttribute("Locked") and "Locked Chest" or "Chest"
            elseif Object.Name == "Toolbox" or Object.Name == "Toolbox_Locked" then
                Label = Object:GetAttribute("Locked") and "Locked Toolbox" or "Toolbox"
            elseif ChestLabels[Object.Name] and ChestLabels[Object.Name] ~= true then
                Label = ChestLabels[Object.Name]
            end
            if Label then Functions.AddESP({ Object = Object, Text = Label, Color = Options.ChestESPColor.Value }, true) end
        else
            Functions.RemoveESP(Object)
        end
    end
end)
Options.ChestESPColor:OnChanged(function(Value)
    for _, Object in Objects.Chests do RushHub.ESPLibrary:UpdateObjectColor(Object, Value) end
end)

Toggles.ItemESPToggle:OnChanged(function(Value)
    for _, Object in Objects.Items do
        if Value then
            local Label = ItemNames[Object.Name] or (Object.Name == "Green_Herb" and "Green Herb")
            if Label then
                Functions.AddESP({ Object = Object, Text = Label, Color = Options.ItemESPColor.Value }, Object:GetAttribute("ParentRoom") ~= nil)
            end
        else
            Functions.RemoveESP(Object)
        end
    end
end)
Options.ItemESPColor:OnChanged(function(Value)
    for _, Object in Objects.Items do RushHub.ESPLibrary:UpdateObjectColor(Object, Value) end
end)

Toggles.CurrencyESPToggle:OnChanged(function(Value)
    for _, Object in Objects.Currency do
        if Value then
            local Label
            if Object.Name == "GoldPile" and Object:GetAttribute("GoldValue") then
                Label = "Gold Pile [" .. Object:GetAttribute("GoldValue") .. "]"
            elseif Object.Name == "StardustPickup" then
                Label = "Stardust Pile"
            end
            if Label then Functions.AddESP({ Object = Object, Text = Label, Color = Options.CurrencyESPColor.Value }, true) end
        else
            Functions.RemoveESP(Object)
        end
    end
end)
Options.CurrencyESPColor:OnChanged(function(Value)
    for _, Object in Objects.Currency do RushHub.ESPLibrary:UpdateObjectColor(Object, Value) end
end)

Toggles.EntityESPToggle:OnChanged(function(Value)
    for _, Object in Objects.Entities do
        if Value then
            local Label = EntityESPLabels[Object.Name]
            if not Label and Entities[Object.Name] then Label = Entities[Object.Name].Alias end
            if Label and Options.EntityESPOptions.Value[Label] then
                Functions.AddESP({ Object = Object, Text = Label, Color = Options.EntityESPColor.Value }, NodeEntities[Label] ~= true)
            else
                Functions.RemoveESP(Object)
            end
        else
            Functions.RemoveESP(Object)
        end
    end
end)
Options.EntityESPOptions:OnChanged(function(Value)
    for _, Object in Objects.Entities do
        if Toggles.EntityESPToggle.Value then
            local Label = EntityESPLabels[Object.Name]
            if not Label and Entities[Object.Name] then Label = Entities[Object.Name].Alias end
            if Label and Options.EntityESPOptions.Value[Label] then
                Functions.AddESP({ Object = Object, Text = Label, Color = Options.EntityESPColor.Value }, NodeEntities[Label] ~= true)
            else
                Functions.RemoveESP(Object)
            end
        else
            Functions.RemoveESP(Object)
        end
    end
end)
Options.EntityESPColor:OnChanged(function(Value)
    for _, Object in Objects.Entities do RushHub.ESPLibrary:UpdateObjectColor(Object, Value) end
end)

Toggles.LadderESPToggle:OnChanged(function(Value)
    for _, Object in Objects.Ladders do
        if Value then Functions.AddESP({ Object = Object, Text = "Ladder", Color = Options.LadderESPColor.Value }, true)
        else Functions.RemoveESP(Object) end
    end
end)
Options.LadderESPColor:OnChanged(function(Value)
    for _, Object in Objects.Ladders do RushHub.ESPLibrary:UpdateObjectColor(Object, Value) end
end)

-- ESP Settings
Groupboxes.Visuals_ESP_Settings:AddToggle("ESPRainbow",     { Text = "Rainbow Effect", Default = false, Tooltip = "Makes the esp objects change colour like a rainbow." })
Groupboxes.Visuals_ESP_Settings:AddToggle("ESPShowDistance",{ Text = "Show Distance",  Default = true,  Tooltip = "Shows how far away your character is from the object." })
Groupboxes.Visuals_ESP_Settings:AddDivider()
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPFillTransparency",        { Text = "Fill Transparency",         Min = 0, Max = 1, Default = 0.85, Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPOutlineTransparency",     { Text = "Outline Transparency",      Min = 0, Max = 1, Default = 0,    Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPTextTransparency",        { Text = "Text Transparency",         Min = 0, Max = 1, Default = 0,    Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPTextOutlineTransparency", { Text = "Text Outline Transparency", Min = 0, Max = 1, Default = 0.5,  Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPFadeTime",                { Text = "Fade Time",                 Min = 0, Max = 1, Default = 0.25, Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPRenderLimit",             { Text = "Render Limit",              Min = 30, Max = 240, Default = 240, Rounding = 0, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPTextSize",                { Text = "Text Size",                 Min = 12, Max = 24, Default = 14, Rounding = 0, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddDropdown("ESPTextFont", {
    Text = "Text Font",
    Values = { "Legacy","Arial","ArialBold","SourceSans","SourceSansBold","SourceSansLight","SourceSansItalic","Bodoni","Garamond","Cartoon","Code","Highway","SciFi","Arcade","Fantasy","Antique","SourceSansSemibold","Gotham","GothamMedium","GothamBold","GothamBlack","AmaticSC","Bangers","Creepster","DenkOne","Fondamento","FredokaOne","GrenzeGotisch","IndieFlower","JosefinSans","Jura","Kalam","LuckiestGuy","Merriweather","Michroma","Nunito","Oswald","PatrickHand","PermanentMarker","Roboto","RobotoCondensed","RobotoMono","Sarpanch","SpecialElite","TitilliumWeb","Ubuntu","BuilderSans","BuilderSansMedium","BuilderSansBold","BuilderSansExtraBold","Arimo","ArimoBold" },
    Default = 11
})
Groupboxes.Visuals_ESP_Settings:AddDivider()
Groupboxes.Visuals_ESP_Settings:AddDropdown("ESPTracersOrigin",  { Text = "Tracer Origin", Values = { "Bottom","Center","Top","Mouse" }, Default = 1 })
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPTracerThickness",  { Text = "Tracer Thickness", Min = 0.5, Max = 2, Default = 0.75, Rounding = 2, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddToggle("ESPTracersToggle",    { Text = "Enable Tracers", Default = false, Tooltip = "Draws a line to highlighted objects." })
Groupboxes.Visuals_ESP_Settings:AddDivider()
Groupboxes.Visuals_ESP_Settings:AddSlider("ESPArrowsRadius",     { Text = "Arrow Radius", Min = 100, Max = 500, Default = 250, Rounding = 0, Compact = true })
Groupboxes.Visuals_ESP_Settings:AddToggle("ESPArrowsToggle",     { Text = "Enable Arrows", Default = false, Tooltip = "Shows arrows that point to off-screen objects." })

RushHub.ESPLibrary:SetRainbow(false)
RushHub.ESPLibrary:SetShowDistance(true)
RushHub.ESPLibrary:SetFillTransparency(0.85)
RushHub.ESPLibrary:SetOutlineTransparency(0)
RushHub.ESPLibrary:SetTextTransparency(0)
RushHub.ESPLibrary:SetTextOutlineTransparency(0.5)
RushHub.ESPLibrary:SetRenderLimit(240)
RushHub.ESPLibrary:SetFadeTime(0.25)
RushHub.ESPLibrary:SetTextSize(14)
RushHub.ESPLibrary:SetFont(Enum.Font.Code)
RushHub.ESPLibrary:SetTracers(false)
RushHub.ESPLibrary:SetTracerSize(0.75)
RushHub.ESPLibrary:SetTracerOrigin("Bottom")
RushHub.ESPLibrary:SetArrows(false)
RushHub.ESPLibrary:SetArrowRadius(250)
RushHub.ESPLibrary:SetDistanceSizeRatio(0.8)

Toggles.ESPRainbow:OnChanged(function(V)        RushHub.ESPLibrary:SetRainbow(V) end)
Toggles.ESPShowDistance:OnChanged(function(V)   RushHub.ESPLibrary:SetShowDistance(V) end)
Options.ESPFillTransparency:OnChanged(function(V)        RushHub.ESPLibrary:SetFillTransparency(V) end)
Options.ESPOutlineTransparency:OnChanged(function(V)     RushHub.ESPLibrary:SetOutlineTransparency(V) end)
Options.ESPTextTransparency:OnChanged(function(V)        RushHub.ESPLibrary:SetTextTransparency(V) end)
Options.ESPTextOutlineTransparency:OnChanged(function(V) RushHub.ESPLibrary:SetTextOutlineTransparency(V) end)
Options.ESPFadeTime:OnChanged(function(V)        RushHub.ESPLibrary:SetFadeTime(V) end)
Options.ESPRenderLimit:OnChanged(function(V)     RushHub.ESPLibrary:SetRenderLimit(V) end)
Options.ESPTextSize:OnChanged(function(V)        RushHub.ESPLibrary:SetTextSize(V) end)
Options.ESPTextFont:OnChanged(function(V)        RushHub.ESPLibrary:SetFont(Enum.Font[V]) end)
Toggles.ESPTracersToggle:OnChanged(function(V)   RushHub.ESPLibrary:SetTracers(V) end)
Options.ESPTracersOrigin:OnChanged(function(V)   RushHub.ESPLibrary:SetTracerOrigin(V) end)
Options.ESPTracerThickness:OnChanged(function(V) RushHub.ESPLibrary:SetTracerSize(V) end)
Toggles.ESPArrowsToggle:OnChanged(function(V)    RushHub.ESPLibrary:SetArrows(V) end)
Options.ESPArrowsRadius:OnChanged(function(V)    RushHub.ESPLibrary:SetArrowRadius(V) end)

-- ════════════════════════════════════════════════════════════════
-- FLOORS TAB
-- ════════════════════════════════════════════════════════════════
Tabs.Floors:UpdateWarningBox({
    Visible = true, Title = "Compatability Warning",
    Text = "Features highlighted in red do not work in the current floor.",
})

Groupboxes.Floors_Automation = ZR_Boxes.Floors_Automation
Groupboxes.Floors_Automation:AddToggle("AutoSteerMinecart", {
    Text = "Auto Steer Minecart", Default = false, Tooltip = "Automatically completes the minecart chase.",
    Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Automation:AddSlider("AutoSteerMinecartTurnDistance", {
    Text = "Turn Distance", Min = 20, Max = 40, Default = 30, Rounding = 0,
    Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Automation:AddSlider("AutoSteerMinecartDuckDistance", {
    Text = "Crouch Distance", Min = 20, Max = 40, Default = 30, Rounding = 0,
    Disabled = not Functions.CheckCompatability({"require"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Automation:AddDivider()
Groupboxes.Floors_Automation:AddToggle("RoomsAutoWalk",             { Text = "Auto Rooms",       Default = false, Tooltip = "Automatically moves and hides from entities in The Rooms." })
Groupboxes.Floors_Automation:AddSlider("RoomsAutoWalkPathfindTimeout", { Text = "Pathfind Timeout", Min = 0.5, Max = 3, Default = 1, Rounding = 1 })
Groupboxes.Floors_Automation:AddToggle("RoomsAutoWalkIgnoreA60",    { Text = "Ignore A-60",      Default = false, Tooltip = "Continues to walk if entity 'A-60' is present, enables position spoof automatically." })
Groupboxes.Floors_Automation:AddToggle("RoomsAutoWalkShowPathToggle", { Text = "Show Path",       Default = false, Tooltip = "Shows the current path of rooms auto-walk." })
Groupboxes.Floors_Automation:AddToggle("RoomsAutoWalkSpoofFootsteps", {
    Text = "Spoof Footsteps", Default = false, Tooltip = "Makes it appear as if your character is walking normally.",
    Disabled = not Functions.CheckCompatability({"hookmetamethod", "newcclosure", "getnamecallmethod"}), DisabledTooltip = Globals.IncompatibleMessage
})

Toggles.RoomsAutoWalk:OnChanged(function()
    for _, Object in Globals.RoomsNodesFolder:GetChildren() do
        if Object.Name == "PathNode" then Object:Destroy() end
    end
end)
Toggles.RoomsAutoWalkShowPathToggle:AddColorPicker("RoomsAutoWalkShowPathColor", { Text = "Path", Default = Color3.fromRGB(0, 255, 0), Transparency = 0 })
Toggles.RoomsAutoWalkShowPathToggle:OnChanged(function(Value)
    for _, Object in Globals.RoomsNodesFolder:GetChildren() do
        if Object.Name == "PathNode" then Object.Transparency = Value and 0.5 or 1 end
    end
end)
Options.RoomsAutoWalkShowPathColor:OnChanged(function(Value)
    for _, Object in Globals.RoomsNodesFolder:GetChildren() do
        if Object.Name == "PathNode" then Object.Color = Value end
    end
end)

Functions.RoomsAutoWalk = {}
Functions.RoomsAutoWalk.GetNearestHidingSpot = function()
    local Nearest = { Distance = math.huge, Object = nil }
    for _, Object in Objects.HidingSpots do
        if Object.PrimaryPart and Object:FindFirstChild("HidePrompt") then
            local Distance = LocalPlayer:DistanceFromCharacter(Object.PrimaryPart.Position)
            if Distance < Nearest.Distance and Object.PrimaryPart.Position.Y > -10 then
                local HiddenPlayer = Object:FindFirstChild("HiddenPlayer", true)
                if HiddenPlayer and not HiddenPlayer.Value then
                    Nearest.Distance = Distance
                    Nearest.Object = Object
                end
            end
        end
    end
    return Nearest.Object
end

local RoomsEntityList = { "RushMoving","AmbushMoving","BackdoorRush","A60","A120","CustomEntity","GlitchRush","GlitchAmbush" }
Functions.RoomsAutoWalk.GetPathfindTarget = function()
    for _, Object in Services.Workspace:GetChildren() do
        if table.find(RoomsEntityList, Object.Name) and Object.PrimaryPart then
            local Y = Object.PrimaryPart.Position.Y
            if Y > -10 and Y < 150 then
                if Object.Name == "A60" and not Toggles.RoomsAutoWalkIgnoreA60.Value or Object.Name ~= "A60" then
                    return Functions.RoomsAutoWalk.GetNearestHidingSpot() or CurrentRooms[tostring(LatestRoom.Value)]:FindFirstChild("RoomExit")
                end
            end
        end
    end
    return CurrentRooms[tostring(LatestRoom.Value)]:FindFirstChild("RoomExit")
end

Connections.RoomsAutoWalkHandler = Services.RunService.Heartbeat:Connect(function()
    if Floor ~= "Rooms" or not Toggles.RoomsAutoWalk.Value or Globals.RoomsAutoWalkActive or not CollisionPart or LatestRoom.Value >= 1000 then return end
    Globals.RoomsAutoWalkActive = true

    local Path = Services.PathfindingService:CreatePath({
        AgentCanJump = true, AgentCanClimb = false, WaypointSpacing = 4,
        AgentRadius = 1.5, AgentHeight = 1.5, Costs = { StuckPart = 8 }
    })

    if Toggles.RoomsAutoWalkIgnoreA60.Value and not Toggles.PositionSpoof.Value then
        Toggles.PositionSpoof:SetValue(true)
    end

    local TargetPart = Functions.RoomsAutoWalk.GetPathfindTarget()
    if not TargetPart then Globals.RoomsAutoWalkActive = false return end

    local TargetPosition
    if TargetPart.Name == "RoomExit" then
        TargetPosition = TargetPart.Position
    elseif TargetPart:FindFirstChild("HidePrompt") then
        for _, Part in TargetPart:GetDescendants() do
            if Part:IsA("BasePart") then Part.CanCollide = false end
        end
        TargetPosition = TargetPart.PrimaryPart.Position
    end

    if CollisionPart.Anchored and not TargetPart:FindFirstChild("HidePrompt") then
        Character:SetAttribute("Hiding", true)
        RemotesFolder.CamLock:FireServer()
        Character:SetAttribute("Hiding", false)
    end

    local CurrentRoom = CurrentRooms[tostring(LatestRoom.Value)]
    if CurrentRoom:FindFirstChild("Door") then CurrentRoom.Door.Door.CanCollide = false end

    if not TargetPosition or LocalPlayer:DistanceFromCharacter(TargetPosition) >= 750 then
        Globals.RoomsAutoWalkActive = false return
    end

    Path:ComputeAsync(CollisionPart.Position, TargetPosition)
    local Waypoints = Path:GetWaypoints()

    if #Waypoints == 0 then
        local RoomExit = CurrentRoom:FindFirstChild("RoomExit")
        if RoomExit then Humanoid:MoveTo(RoomExit.Position) end
        Globals.RoomsAutoWalkActive = false return
    end

    for _, Node in Globals.RoomsNodesFolder:GetChildren() do
        if Node.Name == "PathNode" then Node:Destroy() end
    end

    for _, Waypoint in Waypoints do
        local Block = Instance.new("Part", Globals.RoomsNodesFolder)
        Block.Transparency = Toggles.RoomsAutoWalkShowPathToggle.Value and 0.5 or 1
        Block.Size = Vector3.one
        Block.Position = Waypoint.Position
        Block.Shape = Enum.PartType.Ball
        Block.CanCollide = false
        Block.Anchored = true
        Block.Name = "PathNode"
        Block.Color = Options.RoomsAutoWalkShowPathColor.Value
        Block.Material = Enum.Material.Neon
    end

    local Stuck = false
    for _, Waypoint in Waypoints do
        if Stuck or not Toggles.RoomsAutoWalk.Value then break end
        local Finished = false
        local Start = tick()

        local StepConnection = Services.RunService.RenderStepped:Connect(function()
            if Stuck or not Toggles.RoomsAutoWalk.Value then Finished = true return end
            local NewTarget = Functions.RoomsAutoWalk.GetPathfindTarget()
            if NewTarget and NewTarget:FindFirstChild("HidePrompt") and not TargetPart:FindFirstChild("HidePrompt") then
                Finished = true return
            end
            if TargetPart:FindFirstChild("HidePrompt") then
                local HidePrompt = TargetPart:FindFirstChild("HidePrompt")
                if LocalPlayer:DistanceFromCharacter(TargetPosition) < HidePrompt.MaxActivationDistance
                    and Character:GetAttribute("Hiding") ~= true then
                    Functions.ForceFirePrompt(HidePrompt)
                end
            end
            local FlatPos = Vector3.new(Waypoint.Position.X, RootPart.Position.Y, Waypoint.Position.Z)
            if LocalPlayer:DistanceFromCharacter(FlatPos) < 5 then Finished = true end
            Humanoid:MoveTo(Waypoint.Position)
        end)

        while not Finished do
            if tick() - Start > Options.RoomsAutoWalkPathfindTimeout.Value then
                local StuckBlock = Instance.new("Part", Globals.RoomsNodesFolder)
                StuckBlock.Transparency = 1
                StuckBlock.Size = Vector3.one
                StuckBlock.CFrame = Collision.CFrame
                StuckBlock.Shape = Enum.PartType.Ball
                StuckBlock.CanCollide = false
                StuckBlock.Anchored = true
                StuckBlock.Name = "StuckPart"
                local Modifier = Instance.new("PathfindingModifier", StuckBlock)
                Modifier.Label = "StuckPart"
                Stuck = true
                break
            end
            task.wait()
        end
        StepConnection:Disconnect()
        Humanoid:MoveTo(RootPart.Position)
    end
    Globals.RoomsAutoWalkActive = false
end)

Connections.RoomsHandler = CurrentRooms.ChildAdded:Connect(function(Room)
    for _, Object in Globals.RoomsNodesFolder:GetChildren() do
        if Object.Name == "StuckPart" then Object:Destroy() end
    end

    if Room:GetAttribute("RawName") and string.find(Room:GetAttribute("RawName"), "Eyestalk") then
        local PreviousNode = nil
        local function CreateEyestalkNode(WaypointPos)
            local NewNode = Instance.new("Part")
            NewNode.Size = Vector3.one
            NewNode.Transparency = 1
            NewNode.Parent = Globals.SeekNodesFolder
            NewNode.Anchored = true
            NewNode.Position = WaypointPos
            NewNode.CanCollide = false
            NewNode.Name = "SeekLightNode"
            local PrevNode = PreviousNode or NewNode
            PreviousNode = NewNode
            local NewBeam = Instance.new("Beam")
            NewBeam.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Options.ShowEyestalkPathColor.Value), ColorSequenceKeypoint.new(1, Options.ShowEyestalkPathColor.Value) })
            NewBeam.FaceCamera = true
            NewBeam.Width0 = 0.2
            NewBeam.Width1 = 0.2
            NewBeam.Brightness = 10
            NewBeam.LightInfluence = 0
            NewBeam.LightEmission = 0
            NewBeam.Enabled = true
            local Vis = Toggles.ShowEyestalkPathToggle.Value and 0 or 1
            NewBeam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, Vis), NumberSequenceKeypoint.new(1, Vis) })
            NewBeam.Parent = Globals.SeekNodesFolder
            local A0 = Instance.new("Attachment", NewNode)
            local A1 = Instance.new("Attachment", PrevNode)
            NewBeam.Attachment0 = A0
            NewBeam.Attachment1 = A1
            table.insert(Objects.EyestalkHighlights, NewBeam)
        end

        Room:WaitForChild("RoomEntrance", 9e9)
        Room:WaitForChild("RoomExit", 9e9)

        while not Room:GetAttribute("PathFound") do
            if Toggles.ShowEyestalkPathToggle.Value then
                local EyePath = game:GetService("PathfindingService"):CreatePath({
                    AgentCanJump = false, AgentCanClimb = false, WaypointSpacing = 2, AgentRadius = 1, AgentHeight = 1
                })
                EyePath:ComputeAsync(RootPart.Position, Room.RoomExit.Position)
                if EyePath.Status == Enum.PathStatus.Success then
                    Room:SetAttribute("PathFound", true)
                    for _, Waypoint in EyePath:GetWaypoints() do
                        CreateEyestalkNode(Waypoint.Position)
                        task.wait()
                    end
                    break
                end
            end
            task.wait(0.25)
        end
    end
end)

Groupboxes.Floors_Completion = ZR_Boxes.Floors_Completion
Groupboxes.Floors_Completion:AddButton({
    Text = "Auto Complete Dam Seek",
    Tooltip = "Automatically teleports to and interacts with each water pump.",
    Func = function()
        if LatestRoom.Value < 100 or Floor ~= "Mines" then
            Functions.Notify({Title = "You must be in Room 200 to do this."})
            return
        end
        local IsCutscene = false
        local CutsceneConnection = RemotesFolder.Cutscene.OnClientEvent:Connect(function()
            IsCutscene = true task.wait(7) IsCutscene = false
        end)
        local function GetNextPump()
            local Highest = { Height = -69420, Object = nil }
            for _, Object in pairs(Objects.Objectives) do
                if Object.Name == "WaterPump" and Object:GetAttribute("RushHub_Completed") ~= true then
                    if Object.PrimaryPart and Object.PrimaryPart.Position.Y > Highest.Height then
                        Highest.Object = Object
                        Highest.Height = Object.PrimaryPart.Position.Y
                    end
                end
            end
            return Highest.Object
        end
        local function HandlePump(Pump)
            while task.wait(0.1) do
                if IsCutscene then continue end
                Character:PivotTo(Pump:GetPivot())
                local Prompt = Pump:FindFirstChild("ValvePrompt", true)
                if Prompt then Functions.ForceFirePrompt(Prompt) end
                if Pump:GetAttribute("RushHub_Completed") then break end
            end
        end
        Functions.Notify({Title = "Attempting to complete the valves.", Body = "Please wait."})
        while task.wait(0.1) do
            local Pump = GetNextPump()
            if Pump then HandlePump(Pump) else break end
        end
        Functions.Notify({Title = "Successfully completed the valves."})
    end
})
Groupboxes.Floors_Completion:AddButton({
    Text = "Auto Complete Cringle",
    Tooltip = "Instantly completes the quest.",
    Func = function()
        local TouchPart = CurrentRooms:FindFirstChild("RippleExitDoor", true)
        if TouchPart then Character:PivotTo(TouchPart:GetPivot()) end
    end
})

Groupboxes.Floors_Visuals = ZR_Boxes.Floors_Visuals
Groupboxes.Floors_Visuals:AddToggle("ShowSeekPathToggle", {
    Text = "Show Seek Path", Default = false, Tooltip = "Shows you the correct path in seek chases.",
    Risky = Floor ~= "Mines"
})
Toggles.ShowSeekPathToggle:AddColorPicker("ShowSeekPathColor", { Text = "Seek Path", Default = Color3.fromRGB(0, 255, 0), Transparency = 0 })

local function UpdateBeamVisibility(BeamTable, ColorKey, Visible)
    local Vis = Visible and 0 or 1
    local Seq = NumberSequence.new({ NumberSequenceKeypoint.new(0, Vis), NumberSequenceKeypoint.new(1, Vis) })
    for _, Beam in BeamTable do Beam.Transparency = Seq end
end
local function UpdateBeamColor(BeamTable, Value)
    local Seq = ColorSequence.new({ ColorSequenceKeypoint.new(0, Value), ColorSequenceKeypoint.new(1, Value) })
    for _, Beam in BeamTable do Beam.Color = Seq end
end

Toggles.ShowSeekPathToggle:OnChanged(function(V)  UpdateBeamVisibility(Objects.SeekHighlights, "ShowSeekPathColor", V) end)
Options.ShowSeekPathColor:OnChanged(function(V)   UpdateBeamColor(Objects.SeekHighlights, V) end)

Groupboxes.Floors_Visuals:AddToggle("ShowEyestalkPathToggle", {
    Text = "Show Eyestalk Path", Default = false, Tooltip = "Shows you the correct path in the eyestalk chase.",
    Risky = Floor ~= "Garden"
})
Toggles.ShowEyestalkPathToggle:AddColorPicker("ShowEyestalkPathColor", { Text = "Eyestalk Path", Default = Color3.fromRGB(0, 255, 0), Transparency = 0 })
Toggles.ShowEyestalkPathToggle:OnChanged(function(V) UpdateBeamVisibility(Objects.EyestalkHighlights, "ShowEyestalkPathColor", V) end)
Options.ShowEyestalkPathColor:OnChanged(function(V)  UpdateBeamColor(Objects.EyestalkHighlights, V) end)

Groupboxes.Floors_Bypass = ZR_Boxes.Floors_Bypass
Groupboxes.Floors_Bypass:AddToggle("RemoveSeekTrigger", {
    Text = "Delete Seek Trigger", Default = false, Tooltip = "Disables the 'Seek' chase trigger.",
    Risky = not (Floor == "Fools" or Floor == "OldHotel"),
    Disabled = not Functions.CheckCompatability({"firetouchinterest"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Bypass:AddToggle("RemoveFigure", {
    Text = "Delete Figure", Default = false, Tooltip = "Completely removes the entity 'Figure' (doesn't always work).",
    Risky = not (Floor == "Fools" or Floor == "OldHotel" or Floor == "Mines"),
    Disabled = not Functions.CheckCompatability({"isnetworkowner"}), DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Bypass:AddToggle("AutoRevive", {
    Text = "Infinite Revives", Default = false, Tooltip = "Automatically revives after dying, with unlimited respawns.",
    Risky = not (Floor == "Fools" or Floor == "OldHotel")
})
Groupboxes.Floors_Bypass:AddToggle("FigureGodmode", {
    Text = "Figure Godmode", Default = false, Tooltip = "Prevents 'Figure' from hurting you.",
    Risky = not (Floor == "Fools" or Floor == "OldHotel")
})
Groupboxes.Floors_Bypass:AddDivider()
Groupboxes.Floors_Bypass:AddToggle("RemoveBasementGate",  { Text = "Remove Basement Gate",   Default = false, Tooltip = "Removes the gate from basement rooms.",            Risky = not (Floor == "Fools" or Floor == "OldHotel") })
Groupboxes.Floors_Bypass:AddToggle("RemovePaintingsDoor", { Text = "Remove Paintings Door",  Default = false, Tooltip = "Removes the fireplace doors from painting rooms.", Risky = not (Floor == "Fools" or Floor == "OldHotel") })
Groupboxes.Floors_Bypass:AddToggle("RemoveSkeletonDoor",  { Text = "Remove Skeleton Door",   Default = false, Tooltip = "Removes the skeleton door from the infirmary.",    Risky = Floor ~= "Fools" })

local ObstructionNames = { ThingToOpen = "RemoveBasementGate", MovingDoor = "RemovePaintingsDoor", Wax_Door = "RemoveSkeletonDoor" }
for ObjName, ToggleName in ObstructionNames do
    Toggles[ToggleName]:OnChanged(function(Value)
        for _, Object in Objects.Obstructions do
            if Object.Name == ObjName then
                Object:PivotTo(Value and CFrame.new(-10000, -10000, -10000) or Object:GetAttribute("OriginalPosition"))
            end
        end
    end)
end

Groupboxes.Floors_Farming = ZR_Boxes.Floors_Farming
Groupboxes.Floors_Farming:AddToggle("KnobFarm", {
    Text = "Knob Farm", Default = false, Tooltip = "Automatically gains knobs for you, dies and revives repeatedly.",
})
Groupboxes.Floors_Farming:AddButton({
    Text = "Start Knob Farm",
    Tooltip = "Starts farming knobs, click this when you have enough gold.",
    Func = function()
        if LatestRoom.Value ~= 0 then
            Functions.Notify({Title = "You must be in Room 0 to use this."})
            return
        end
        if LocalPlayer.PlayerGui:FindFirstChild("TopbarUI") then
            local GoldCount = LocalPlayer.PlayerGui.TopbarUI.Topbar.StatsTopbarHandler.StatModules.Gold.GoldVal
            if GoldCount.Value <= 0 then
                Functions.Notify({Title = "You must have gold to do this."})
                return
            end
        end
        Globals.KnobFarmStarted = true
    end
})
Groupboxes.Floors_Farming:AddDivider()
Groupboxes.Floors_Farming:AddButton({
    Text = "Start Death Farm", DoubleClick = true,
    Tooltip = "Automatically farms deaths, joining new runs.",
    Func = function()
        if Functions.CheckCompatability({"fireproximityprompt", "firesignal"}) then
            Functions.Notify({Title = "Death Farm", Body = "Starting death farm..."})
        else
            Functions.Notify({Title = "Incompatible", Body = Globals.IncompatibleMessage})
        end
    end,
    Disabled = not Functions.CheckCompatability({"fireproximityprompt", "firesignal"}),
    DisabledTooltip = Globals.IncompatibleMessage
})
Groupboxes.Floors_Farming:AddButton({
    Text = "Copy Death Farm Loadstring", DoubleClick = false,
    Tooltip = "Copies the death farm loadstring to your clipboard.",
    Func = function()
        if Functions.CheckCompatability({"fireproximityprompt", "firesignal"}) then
            toclipboard("loadstring(game:HttpGet('https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua'))()")
            Library:Notify("Loadstring has been copied to your clipboard.")
        end
    end,
    Disabled = not Functions.CheckCompatability({"fireproximityprompt", "firesignal"}),
    DisabledTooltip = Globals.IncompatibleMessage
})

Toggles.KnobFarm:OnChanged(function(Value)
    if Value then
        Functions.Notify({Title = "Please collect some gold to earn knobs.", Body = "Click 'Start Knob Farm' when you're ready."})
    else
        Globals.KnobFarmStarted = false
    end
end)

Globals.KnobFarmActive = false
Globals.KnobFarmStarted = false
Connections.KnobFarm = Services.RunService.Heartbeat:Connect(function()
    if Toggles.KnobFarm.Value and Globals.KnobFarmStarted then
        if not Globals.KnobFarmActive then
            Globals.KnobFarmActive = true
            if Functions.CheckCompatability({"replicatesignal"}) then
                RushHub.Environment.replicatesignal(LocalPlayer.Kill)
            else
                RemotesFolder.Underwater:FireServer(true)
            end
            while task.wait() do
                if LocalPlayer:GetAttribute("Alive") then break end
            end
            RemotesFolder.Statistics:FireServer()
            task.wait(0.25)
            Globals.KnobFarmActive = false
        end
    end
end)

-- ════════════════════════════════════════════════════════════════
-- METAMETHOD HOOKS
-- ════════════════════════════════════════════════════════════════
local MainHook
local OtherHook
if Functions.CheckCompatability({"hookmetamethod", "newcclosure", "getnamecallmethod"}) then
    MainHook = RushHub.Environment.hookmetamethod(game, "__namecall", RushHub.Environment.newcclosure(function(Self, ...)
        local Args = { ... }
        if RushHub and RushHub.Environment then
            local Method = RushHub.Environment.getnamecallmethod()
            if Self.Name == "Crouch" and Method == "FireServer" then
                if Toggles.CrouchSpoof.Value or Toggles.PositionSpoof.Value then Args[1] = true end
                Args[2] = true
            end
            if Self.Name == "ClutchHeartbeat" and Method == "FireServer" and Toggles.AutoHeartbeatMinigame.Value
                or Self.Name == "HideMonster" and Method == "FireServer" and Toggles.AutoHeartbeatMinigame.Value then
                return
            end
            if Self.Name == "MotorReplication" and Method == "FireServer" then
                local DoBypass = (Toggles.BypassEyes.Value and Globals.IsEyes) or (Toggles.BypassLookman.Value and Globals.IsLookman)
                if DoBypass then
                    if Floor == "Fools" or Floor == "OldHotel" then
                        Args[1] = 0 Args[2] = (Globals.SpoofOffset == 200 and 65 or -65) Args[3] = 0 Args[4] = false
                    else
                        Args[1] = -650
                    end
                end
            end
        end
        return MainHook(Self, table.unpack(Args))
    end))

    OtherHook = RushHub.Environment.hookmetamethod(game, "__index", RushHub.Environment.newcclosure(function(Self, Property)
        local Real = OtherHook(Self, Property)
        if Property == "MoveDirection" and Self == Humanoid and Globals.RoomsAutoWalkActive
            and Toggles.RoomsAutoWalkSpoofFootsteps.Value and Floor == "Rooms"
            and not Character:GetAttribute("Hiding") then
            return RootPart.CFrame.LookVector
        end
        return Real
    end))
end

if Services.ReplicatedStorage:FindFirstChild("ModulesClient") then
    ClientModules = Services.ReplicatedStorage.ModulesClient
else
    ClientModules = Services.ReplicatedStorage.ClientModules
end

Modules = {
    Glitch         = ClientModules.EntityModules.Glitch,
    Shade          = ClientModules.EntityModules.Shade,
    Void           = ClientModules.EntityModules:FindFirstChild("Void"),
    SpiderJumpscare = nil, A90 = nil, Screech = nil, Dread = nil, GlitchScreech = nil,
}

-- ════════════════════════════════════════════════════════════════
-- CHARACTER HANDLER
-- ════════════════════════════════════════════════════════════════
local CharacterOldConnectionKeys = {
    "MainHandler", "JumpHandler", "SlideHandler", "LibraryCodeHandler1", "LibraryCodeHandler2",
    "OxygenConnection", "AnimationHandler", "AutoHideConnection", "AutoReviveHandler",
    "SHMFixer", "AnticheatDisabler", "AnticheatEnableDetector1", "AnticheatEnableDetector2",
    "AutoSteerMinecartDuckHandler", "AutoSolveAnchorsConnection", "InfiniteJumpsConnection1", "InfiniteJumpsConnection2",
    "FootstepHandler"
}

Globals.IsTyping = false
Connections.TextBoxConnection1 = Services.UserInputService.TextBoxFocused:Connect(function() Globals.IsTyping = true end)
Connections.TextBoxConnection2 = Services.UserInputService.TextBoxFocusReleased:Connect(function() Globals.IsTyping = false end)

Functions.HandleCharacter = function(NewCharacter)
    for _, Key in CharacterOldConnectionKeys do
        if Connections[Key] then Connections[Key]:Disconnect() Connections[Key] = nil end
    end

    while not LocalPlayer.PlayerGui:FindFirstChild("MainUI") do task.wait() end

    Character = NewCharacter
    Humanoid = NewCharacter:WaitForChild("Humanoid", 9e9)
    RootPart = NewCharacter:FindFirstChild("HumanoidRootPart")
    Camera   = Services.Workspace.CurrentCamera

    Globals.OldCamera = Camera
    Globals.MainUI = LocalPlayer.PlayerGui.MainUI

    Collision = NewCharacter:WaitForChild("Collision")
    CollisionPart  = NewCharacter:FindFirstChild("CollisionPart") or NewCharacter:FindFirstChild("Collision")
    CollisionClone = Collision:Clone()
    CollisionClone.Parent = NewCharacter
    CollisionClone.Name = "CollisionClone"
    CollisionClone.Massless = true

    CollisionPartClone = CollisionPart:Clone()
    CollisionPartClone.Parent = NewCharacter
    CollisionPartClone.Name = "CollisionPartClone"
    CollisionPartClone.CanCollide = false
    CollisionPartClone.Massless = true
    if CollisionPartClone:FindFirstChild("CollisionCrouch") then CollisionPartClone.CollisionCrouch:Destroy() end

    Character:SetAttribute("SpeedBoost", 0)
    Character:SetAttribute("SpeedBoostBehind", 0)
    Character:SetAttribute("SpeedBoostExtra", 0)

    OldJump  = NewCharacter:GetAttribute("CanJump")
    OldSlide = NewCharacter:GetAttribute("CanSlide")
    if Toggles.EnableCharacterJump.Value  then Character:SetAttribute("CanJump",  true) end
    if Toggles.EnableCharacterSlide.Value then Character:SetAttribute("CanSlide", true) end

    if Functions.CheckCompatability({"require"}) then
        Main_Game = RushHub.Environment.require(Globals.MainUI.Initiator.Main_Game)
    end
    if Main_Game and Toggles.RemoveCameraBobbing.Value then Main_Game.spring.Speed = 9e9 end

    if Main_Game and Functions.CheckCompatability({"require"}) then
        local Controls = require(LocalPlayer.PlayerScripts.PlayerModule):GetControls()
        local OriginalGetMoveVector = Controls.GetMoveVector
        Globals.OriginalGetMoveVector = OriginalGetMoveVector
        Controls.GetMoveVector = function(...)
            if Toggles.AutoSteerMinecart.Value and Floor == "Mines" then
                local Node = Globals.NearestTurnNode
                if Node and Functions.GetMinecart() then
                    local Turn = Node:GetAttribute("Turn")
                    return Turn == "Left" and Vector3.new(-1, 0, 0) or Turn == "Right" and Vector3.new(1, 0, 0) or Vector3.zero
                end
            end
            return OriginalGetMoveVector(...)
        end
    end

    Globals.AutoMinecartDucked = false
    Globals.LastDuck = tick()
    Connections.AutoSteerMinecartDuckHandler = Services.RunService.Heartbeat:Connect(function()
        if not Toggles.AutoSteerMinecart.Value or not Functions.GetMinecart() or tick() - Globals.LastDuck < 0.1 then return end
        Globals.NearestTurnNode = Functions.GetNearestTurnNode()
        if not Globals.AutoMinecartDucked and Functions.GetNearestDuckBoard() then
            Main_Game.crouch(true)
            Globals.AutoMinecartDucked = true
        elseif not Functions.GetNearestDuckBoard() and Globals.AutoMinecartDucked then
            Main_Game.crouch(false)
            Globals.AutoMinecartDucked = false
        end
        if Main_Game then Main_Game.fovtarget = Options.FieldOfView.Value else Camera.FieldOfView = Options.FieldOfView.Value end
        Globals.LastDuck = tick()
    end)

    Globals.AnticheatDisabled = false

    local UIModules = Globals.MainUI.Initiator.Main_Game.RemoteListener.Modules
    Modules.A90             = UIModules:FindFirstChild("A90")
    Modules.Screech         = UIModules.Screech
    Modules.Dread           = UIModules:FindFirstChild("Dread")
    Modules.SpiderJumpscare = UIModules.SpiderJumpscare

    if Toggles.RemoveScreech.Value    then Modules.Screech.Name = "Screech_Disabled" end
    if Toggles.RemoveA90.Value and Modules.A90   then Modules.A90.Name = "A90_Disabled" end
    if Toggles.RemoveDread.Value and Modules.Dread then Modules.Dread.Name = "Dread_Disabled" end
    if Toggles.DisableTimothyJumpscare.Value then Modules.SpiderJumpscare.Name = "SpiderJumpscare_Disabled" end

    if Toggles.DisableHideVignette.Value then
        local Vignette = Globals.MainUI:FindFirstChild("HideVignette") or Globals.MainUI.MainFrame:FindFirstChild("HideVignette")
        if Vignette then Vignette.Image = "Disabled" end
    end
    if Toggles.RemoveInteractingSounds.Value then
        local PS = Globals.MainUI.Initiator.Main_Game.PromptService
        PS.Triggered.Volume = 0 PS.Holding.Volume = 0 PS.Notification.Volume = 0
        Globals.MainUI.Initiator.Main_Game.Reminder.Caption.Volume = 0
    end
    if Toggles.DisableEntityJumpscares.Value then
        local JS = Globals.MainUI.Initiator.Main_Game.RemoteListener:FindFirstChild("Jumpscares")
        if JS then JS.Name = "Jumpscares_Disabled" end
    end

    local Cutscenes = Globals.MainUI.Initiator.Main_Game.RemoteListener.Cutscenes
    for _, Object in pairs(Cutscenes:GetChildren()) do
        if table.find(CutsceneNames, Object.Name) and Object:IsA("ModuleScript") then
            Object:SetAttribute("OriginalName", Object.Name)
            if Toggles.RemoveCutscenes.Value then Object.Name = Object.Name .. "_Disabled" end
        end
    end
    for _, Object in pairs(FloorReplicated:GetChildren()) do
        if table.find(CutsceneNames, Object.Name) and Object:IsA("ModuleScript") then
            Object:SetAttribute("OriginalName", Object.Name)
            if Toggles.RemoveCutscenes.Value then Object.Name = Object.Name .. "_Disabled" end
        end
    end

    CustomPhysics = PhysicalProperties.new(100, RootPart.CustomPhysicalProperties.Friction, RootPart.CustomPhysicalProperties.Elasticity, RootPart.CustomPhysicalProperties.FrictionWeight, RootPart.CustomPhysicalProperties.ElasticityWeight)
    for _, Part in NewCharacter:GetDescendants() do
        if Part:IsA("BasePart") then
            PartProperties[Part] = Part.CustomPhysicalProperties
            if Toggles.RemoveAcceleration.Value then Part.CustomPhysicalProperties = CustomPhysics end
        end
    end

    Connections.LibraryCodeHandler1 = LocalPlayer.PlayerGui.PermUI.Hints.ChildAdded:Connect(function()
        if Toggles.NotifyLibraryCode.Value then
            local Code = Functions.GetLibraryCode()
            if Code and not Code:find("_") and not Globals.LibraryCodeFound then
                local Lock = Services.Workspace:FindFirstChild("Padlock", true)
                Functions.Notify({ Title = "Padlock code found!", Body = "The code is: '" .. Code .. "'", Time = Toggles.NotifyKeepNotifications.Value and Lock or 15 })
                Globals.LibraryCodeFound = true
            end
        end
    end)

    Connections.LibraryCodeHandler2 = Character.ChildAdded:Connect(function(Child)
        if (Child.Name == "LibraryHintPaper" or Child.Name == "LibraryHintPaperHard") and Toggles.NotifyLibraryCode.Value then
            local Code = Functions.GetLibraryCode()
            if Code and not Code:find("_") and not Globals.LibraryCodeFound then
                local Lock = Services.Workspace:FindFirstChild("Padlock", true)
                Functions.Notify({ Title = "Padlock code found!", Body = "The code is: '" .. Code .. "'", Time = Toggles.NotifyKeepNotifications.Value and Lock or 15 })
                Globals.LibraryCodeFound = true
            end
        end
    end)

    Connections.FootstepHandler = Character.ChildAdded:Connect(function(Object)
        if Object:IsA("Sound") and Object.Name == "Sound" and Toggles.RemoveFootstepSounds.Value then Object.Volume = 0 end
    end)

    Globals.OldOxygen = Character:GetAttribute("Oxygen")
    Connections.OxygenConnection = Character:GetAttributeChangedSignal("Oxygen"):Connect(function()
        local NewOxy = Character:GetAttribute("Oxygen")
        if NewOxy < Globals.OldOxygen and Toggles.NotifyOxygen.Value then
            Functions.Caption(Functions.FormatOxygen(NewOxy), true)
        end
        Globals.OldOxygen = NewOxy
    end)

    Connections.AutoReviveHandler = LocalPlayer:GetAttributeChangedSignal("Alive"):Connect(function()
        if LocalPlayer:GetAttribute("Alive") == false and Toggles.AutoRevive.Value then
            if Floor == "Fools" or Floor == "OldHotel" then
                while LocalPlayer:GetAttribute("Alive") ~= true do
                    RemotesFolder.Revive:FireServer()
                    task.wait(0.5)
                end
            end
        end
    end)

    Connections.SHMFixer = RootPart:GetPropertyChangedSignal("Anchored"):Connect(function()
        task.wait()
        if Floor == "Fools" and RootPart.Anchored and Character:GetAttribute("Hiding") ~= true then
            RootPart.Anchored = false
        end
    end)

    Connections.AnticheatDisabler = Character:GetAttributeChangedSignal("Climbing"):Connect(function()
        if Character:GetAttribute("Climbing") == true and Toggles.DisableAnticheat.Value and not Globals.AnticheatDisabled then
            task.wait(0.25)
            Character:SetAttribute("Climbing", false)
            Functions.Notify({ Title = "Successfully disabled the anticheat.", Body = "It will be re-enabled after a cutscene or halt room." })
            Globals.AnticheatDisabled = true
        end
    end)

    Connections.AnticheatEnableDetector1 = RemotesFolder:WaitForChild("Cutscene").OnClientEvent:Connect(function(CutsceneName)
        if Globals.AnticheatDisabled and not CutsceneName:find("SewerSeek") then
            Globals.AnticheatDisabled = false
            Functions.Notify({ Title = "The anticheat has been re-enabled.", Body = "Interact with a ladder to disable it again." })
        end
    end)

    Connections.AnticheatEnableDetector2 = RemotesFolder:WaitForChild("UseEnemyModule").OnClientEvent:Connect(function(ModuleName)
        if ModuleName == "Void" or ModuleName == "Glitch" then
            if Globals.AnticheatDisabled then
                Globals.AnticheatDisabled = false
                Functions.Notify({ Title = "The anticheat has been re-enabled.", Body = "Interact with a ladder to disable it again." })
            end
            LocalPlayer:SetAttribute("CurrentRoom", LatestRoom.Value)
        end
    end)

    Connections.AnimationHandler = Character.ChildAdded:Connect(function()
        local ToolNames = { "Lockpick","Shears","SkeletonKey","Key","GeneratorFuse","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
        local Tool
        for _, Name in ToolNames do Tool = Character:FindFirstChild(Name) if Tool then break end end
        if not Tool then return end
        local UseAnim = Tool:FindFirstChild("use", true) or Tool:FindFirstChild("promptanim", true)
        if UseAnim then
            UseAnim = Humanoid:LoadAnimation(UseAnim)
            UseAnim.Priority = Enum.AnimationPriority.Action4
            Globals.UseAnimation = UseAnim
        end
        local UseAnimBreak = Tool:FindFirstChild("usefinish", true) or Tool:FindFirstChild("promptanimend", true) or Tool:FindFirstChild("lockpickuse", true)
        if UseAnimBreak then
            UseAnimBreak = Humanoid:LoadAnimation(UseAnimBreak)
            UseAnimBreak.Priority = Enum.AnimationPriority.Action4
            Globals.UseAnimationBreak = UseAnimBreak
        end
    end)

    Connections.JumpHandler = Character:GetAttributeChangedSignal("CanJump"):Connect(function()
        local Val = Character:GetAttribute("CanJump")
        if Toggles.EnableCharacterJump.Value and Val ~= true or not Toggles.EnableCharacterJump.Value then OldJump = Val end
        if Toggles.EnableCharacterJump.Value then Character:SetAttribute("CanJump", true) end
    end)

    Connections.SlideHandler = Character:GetAttributeChangedSignal("CanSlide"):Connect(function()
        local Val = Character:GetAttribute("CanSlide")
        if Toggles.EnableCharacterSlide.Value and Val ~= true or not Toggles.EnableCharacterSlide.Value then OldSlide = Val end
        if Toggles.EnableCharacterSlide.Value then Character:SetAttribute("CanSlide", true) end
    end)

    Connections.InfiniteJumpsConnection1 = Services.UserInputService.InputBegan:Connect(function(Input)
        if Input.KeyCode == Enum.KeyCode.Space and Toggles.InfiniteJumps.Value and not Globals.IsTyping then
            Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)

    local JumpButton = Globals.MainUI.MainFrame.MobileButtons:FindFirstChild("JumpButton")
    if JumpButton then
        Connections.InfiniteJumpsConnection2 = JumpButton.MouseButton1Down:Connect(function()
            if Toggles.InfiniteJumps.Value then Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end

    Globals.SpoofOffset = 0
    Globals.LastAutoHide = tick()
    Connections.AutoHideConnection = Services.RunService.Heartbeat:Connect(function()
        if not Toggles.AutoClosetToggle.Value or tick() - Globals.LastAutoHide <= 0.1 then
            Globals.AutoClosetActive = false return
        end
        local Entity = Functions.GetNearestEntity(true, Options.AutoClosetEntityList.Value)
        local EntityNearby = Entity and LocalPlayer:DistanceFromCharacter(Entity.PrimaryPart.Position) <= (EntityDistances[Entity.Name] or 150)
        if Character:GetAttribute("Hiding") == true then
            Globals.AutoClosetActive = false
            Globals.SpectateEntity = nil
            if not EntityNearby then RemotesFolder.CamLock:FireServer() end
            Globals.LastAutoHide = tick() return
        end
        if not Entity or not EntityNearby then
            Globals.SpectateEntity = nil
            Globals.AutoClosetActive = false
            Globals.LastAutoHide = tick() return
        end
        local Closet = Functions.GetNearestHidingSpot()
        if Character:GetAttribute("Hiding") ~= true and Closet then
            local Prompt = Closet:FindFirstChild("HidePrompt") or Closet:FindFirstChild("HidingPrompt")
                or Closet:FindFirstChild("HidePrompt", true) or Closet:FindFirstChild("HidingPrompt", true)
            if not Prompt then
                for _, Child in Closet:GetDescendants() do
                    if (Child:IsA("ProximityPrompt") or Child:IsA("InteractPrompt")) and (Child.Name == "HidePrompt" or Child.Name == "HidingPrompt") then
                        Prompt = Child break
                    end
                end
            end
            if Prompt then
                Globals.AutoClosetActive = true
                Functions.ForceFirePrompt(Prompt)
            end
        end
        if Character:GetAttribute("Hiding") then
            if Toggles.SpectateEntityToggle.Value and Entity.PrimaryPart then Globals.SpectateEntity = Entity end
        end
        Globals.LastAutoHide = tick()
    end)

    Globals.LastAutoAnchor = tick()
    Connections.AutoSolveAnchorsConnection = Services.RunService.Heartbeat:Connect(function()
        if not Toggles.AutoSolveAnchors.Value then return end
        if not Globals.MainUI:FindFirstChild("AnchorHintFrame") then return end
        if tick() - Globals.LastAutoAnchor <= 0.1 then return end
        local Anchor = Functions.GetCurrentAnchor()
        if Anchor and LocalPlayer:DistanceFromCharacter(Anchor.PrimaryPart.Position) < Anchor.ActivateEventPrompt.MaxActivationDistance and not Anchor:GetAttribute("Activated") then
            Anchor:WaitForChild("AnchorRemote"):InvokeServer(Globals.MainUI.AnchorHintFrame.Code.Text)
        end
        Globals.LastAutoAnchor = tick()
    end)

    Globals.ManipulateBody = Instance.new("BodyVelocity")
    Globals.ManipulateBody.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    Globals.FlyBody = Instance.new("BodyVelocity")
    Globals.FlyBody.MaxForce = Vector3.new(9e9, 9e9, 9e9)

    Globals.SelfKilled = false
    Globals.ThirdPersonParts = {}
    for _, Object in Character:GetDescendants() do
        if Object:IsA("Accessory") and Object:FindFirstChild("Handle") then table.insert(Globals.ThirdPersonParts, Object.Handle) end
    end
    table.insert(Globals.ThirdPersonParts, Character:WaitForChild("Head"))

    Globals.LastAnimationCheck = tick()
    Globals.LastCrouchFire = tick()
    Globals.OriginalC1 = Character.LowerTorso.Root.C1

    local RayParams = RaycastParams.new()
    RayParams.FilterType = Enum.RaycastFilterType.Exclude

    local MainFrame = Globals.MainUI:FindFirstChild("MainFrame")
    if MainFrame and MainFrame:FindFirstChild("SurgeVignette") then
        Globals.SurgeFrame = MainFrame.SurgeVignette
        if Toggles.RemoveSurge.Value then Globals.SurgeFrame.Name = "SurgeVignette_Disabled" end
    end

    Connections.MainHandler = Services.RunService.RenderStepped:Connect(function()
        if Services.Workspace:FindFirstChild("Camera") then Camera = Services.Workspace:FindFirstChild("Camera") end
        if Toggles.SpeedBoostToggle.Value then Humanoid.WalkSpeed = Functions.GetCurrentSpeed() + Options.SpeedBoostSlider.Value end
        if Globals.Lagging or (Options.SpeedBoostSlider.Value <= 6 and Options.FlySpeed.Value <= 21) then CollisionPartClone.Massless = true end
        Globals.IsEyes    = Services.Workspace:FindFirstChild("Eyes") ~= nil or Services.Workspace:FindFirstChild("Lookman") ~= nil
        Globals.IsLookman = Services.Workspace:FindFirstChild("BackdoorLookman") ~= nil

        if Toggles.AmbientToggle.Value then
            Services.TweenService:Create(Services.Lighting, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), { Ambient = Options.AmbientColor.Value }):Play()
        end

        if Main_Game then
            if Toggles.RemoveCameraShake.Value then Main_Game.csgo = CFrame.new() end
            if Toggles.ViewmodelOffsetToggle.Value then
                Main_Game.tooloffset = Vector3.new(Options.ViewmodelOffsetX.Value, Options.ViewmodelOffsetY.Value, Options.ViewmodelOffsetZ.Value)
            else
                Main_Game.tooloffset = Vector3.zero
            end
        end

        if Globals.SelfKilled and Globals.MainUI:FindFirstChild("Statistics") then
            Globals.MainUI.Statistics.Death.Text = "Died to ZRHUB"
        end

        local MainFrame = Globals.MainUI:FindFirstChild("MainFrame")
        if MainFrame then
            local Effects = MainFrame.Healthbar:FindFirstChild("Effects")
            if Effects and Effects:FindFirstChild("Crouching") then Effects.Crouching.Visible = Functions.IsCrouching() end
        end

        if (Toggles.CrouchSpoof.Value or Toggles.PositionSpoof.Value) and RemotesFolder:FindFirstChild("Crouch") then
            RemotesFolder.Crouch:FireServer(true, true)
        end

        if Floor ~= "Fools" and Floor ~= "OldHotel" and not Camera:FindFirstChild("MinecartRig") then
            RootPart.CanCollide = false
        end

        for _, Part in Character:GetChildren() do
            if Part:IsA("BasePart") then Part.CanCollide = false end
        end

        if LocalPlayer:GetAttribute("Alive") == true then
            Services.SoundService:WaitForChild("Main").Volume = 1
        end

        if Floor == "OldHotel" or Floor == "Fools" then
            local SpoofOffset = Toggles.PositionSpoof.Value and Functions.GetNearestEntity() and 200 or Toggles.FigureGodmode.Value and Functions.GetNearestFigure() and 200 or 0
            Globals.SpoofOffset = SpoofOffset
            Collision.Position = RootPart.Position + Vector3.new(0, SpoofOffset, 0)
            Collision.CanCollide = false
            if Floor == "Fools" then
                Collision.CollisionCrouch.CanCollide = false
                CollisionClone.CollisionCrouch.CanCollide = false
            end
            RootPart.CanCollide = not (Toggles.NoclipToggle.Value or Toggles.VelocityManipulationToggle.Value)
        else
            Collision.CanCollide = false
            if Collision:FindFirstChild("CollisionCrouch") then Collision.CollisionCrouch.CanCollide = false end
            if CollisionClone:FindFirstChild("CollisionCrouch") then
                local IsCrouch = Functions.IsCrouching()
                CollisionClone.CanCollide = not (Toggles.NoclipToggle.Value or Toggles.VelocityManipulationToggle.Value or IsCrouch)
                CollisionClone.CollisionCrouch.CanCollide = not (Toggles.NoclipToggle.Value or Toggles.VelocityManipulationToggle.Value or not IsCrouch)
            else
                RootPart.CanCollide = not (Toggles.NoclipToggle.Value or Toggles.VelocityManipulationToggle.Value)
            end
            if Character:FindFirstChild("LowerTorso") and Character.LowerTorso:FindFirstChild("Root") then
                Character.LowerTorso.Root.C1 = Globals.OriginalC1 * CFrame.new(0, Toggles.PositionSpoof.Value and -2.346 or 0, 0)
            end
            local SpoofY = Toggles.PositionSpoof.Value and 2.328 or 0.18
            Collision.Position     = RootPart.Position + Vector3.new(0, SpoofY, 0)
            CollisionPart.Position = RootPart.Position + Vector3.new(0, SpoofY, 0)
            if Collision:FindFirstChild("CollisionCrouch") and CollisionClone:FindFirstChild("CollisionCrouch") then
                local CrouchY = Toggles.PositionSpoof.Value and 1.328 or -0.982
                Collision.CollisionCrouch.Position = RootPart.Position + Vector3.new(0, CrouchY, 0)
                CollisionClone.CollisionCrouch.CollisionGroup = Collision.CollisionCrouch.CollisionGroup
            end
            if CollisionClone:FindFirstChild("CollisionCrouch") then
                CollisionClone.CollisionCrouch.Position = RootPart.Position + Vector3.new(0, Toggles.PositionSpoof.Value and 0.75 or -0.982, 0)
            end
        end

        CollisionClone.CollisionGroup = Collision.CollisionGroup
        CollisionClone.Position = RootPart.Position + Vector3.new(0, Toggles.PositionSpoof.Value and 1.75 or 0.18, 0)

        if Toggles.VelocityManipulationToggle.Value and Options.VelocityManipulationMode.Value == "Velocity" then
            Globals.ManipulateBody.Parent = RootPart
            Globals.ManipulateBody.Velocity = RootPart.CFrame.LookVector * 2.25
        else
            Globals.ManipulateBody.Parent = nil
        end

        if Toggles.VelocityManipulationToggle.Value and Options.VelocityManipulationMode.Value == "Pivot" and Floor ~= "Fools" and Floor ~= "OldHotel" then
            Character:PivotTo(Camera:GetPivot() * CFrame.new(0, 0, 2560))
        end

        if Toggles.FlyToggle.Value then
            Globals.FlyBody.Parent = RootPart
            Globals.FlyBody.Velocity = Functions.GetFlyVelocity() * Options.FlySpeed.Value
        else
            Globals.FlyBody.Parent = nil
        end

        local DoEyesBypass = (Toggles.BypassEyes.Value and Globals.IsEyes) or (Toggles.BypassLookman.Value and Globals.IsLookman)
        if DoEyesBypass then
            if Floor == "Fools" or Floor == "OldHotel" then
                RemotesFolder.MotorReplication:FireServer(0, (Globals.SpoofOffset == 200 and 65 or -65), 0, false)
            else
                RemotesFolder.MotorReplication:FireServer(-650)
            end
        end

        if RemotesFolder:FindFirstChild("Crouch") and tick() - Globals.LastCrouchFire > 0.1 then
            local IsCrouch = Functions.IsCrouching()
            if Toggles.CrouchSpoof.Value or Toggles.PositionSpoof.Value then IsCrouch = true end
            RemotesFolder.Crouch:FireServer(IsCrouch, true)
            Globals.LastCrouchFire = tick()
        end

        if tick() - Globals.LastAnimationCheck > 0.1 then
            local Sliding = false
            for _, Anim in Humanoid:GetPlayingAnimationTracks() do
                if Anim.Name == "Slide" then Sliding = true break end
            end
            Globals.Sliding = Sliding
            Globals.LastAnimationCheck = tick()
        end

        Character:SetAttribute("Sliding", Globals.Sliding)
        if Character:GetAttribute("Crouching") ~= Functions.IsCrouching() then
            Character:SetAttribute("Crouching", Functions.IsCrouching())
        end

        RayParams.FilterDescendantsInstances = { Character }
        local TPOffset = CFrame.new(Options.ThirdPersonOffsetX.Value, Options.ThirdPersonOffsetY.Value, Options.ThirdPersonOffsetZ.Value)
        local Direction = (Camera.CFrame * TPOffset).Position - Camera.CFrame.Position
        local WallResult = Services.Workspace:Spherecast(Camera.CFrame.Position, 0.2, Direction, RayParams)

        if Toggles.ThirdPersonToggle.Value then
            if Toggles.ThirdPersonWallCheck.Value and WallResult and WallResult.Instance.CanCollide then
                local NewPos = Camera.CFrame.Position + Direction.Unit * WallResult.Distance
                Camera.CFrame = CFrame.new(NewPos, NewPos + Camera.CFrame.LookVector)
            else
                Camera.CFrame = Camera.CFrame * TPOffset
            end
        end

        for _, Part in Globals.ThirdPersonParts do
            Part.Transparency = Toggles.ThirdPersonToggle.Value and 0 or 1
            Part.LocalTransparencyModifier = Toggles.ThirdPersonToggle.Value and 0 or 1
        end

        if Globals.SpectateEntity and Toggles.AutoClosetToggle.Value and Toggles.SpectateEntityToggle.Value then
            local Entity = Globals.SpectateEntity
            local CamPosition
            if Options.SpecateEntityMode.Value == "Player to Entity" then
                CamPosition = CFrame.lookAt(Character.Head.Position, Entity.PrimaryPart.Position)
            else
                CamPosition = CFrame.lookAt(Entity.PrimaryPart.Position, Character.Head.Position)
            end
            Camera.CFrame = CamPosition
        end

        if Toggles.FOVToggle.Value then
            if Main_Game then task.wait() Main_Game.fovtarget = Options.FieldOfView.Value else Camera.FieldOfView = Options.FieldOfView.Value end
        end

        if Toggles.RemoveClosetDelay.Value and Humanoid.MoveDirection ~= Vector3.zero
            and (CollisionPart.Anchored or RootPart.Anchored)
            and Character:GetAttribute("AnimatingClient") ~= true and Character:GetAttribute("Hiding") == true then
            RemotesFolder.CamLock:FireServer()
        end

        local ClosestPlayer = { Distance = math.huge, Object = nil }
        for _, Player in Services.Players:GetPlayers() do
            if Player.Character and Player ~= LocalPlayer then
                local Root = Player.Character:FindFirstChild("HumanoidRootPart")
                if Root then
                    local D = (Camera.CFrame.Position - Root.Position).Magnitude
                    if D < ClosestPlayer.Distance then ClosestPlayer.Distance = D ClosestPlayer.Object = Player end
                end
            end
        end
        if ClosestPlayer.Object and LocalPlayer:GetAttribute("Alive") ~= true then
            LocalPlayer:SetAttribute("CurrentRoom", ClosestPlayer.Object:GetAttribute("CurrentRoom"))
        end
    end)

    task.wait(1)
    if Toggles.PositionSpoof.Value and Floor ~= "Fools" and Floor ~= "OldHotel" then
        RootPart.CFrame = RootPart.CFrame * CFrame.new(0, -2.346, 0)
        Humanoid.HipHeight = 0.05
        RemotesFolder.Crouch:FireServer(true, true)
    end

    local Jam = Globals.MainUI.Initiator.Main_Game.Health:FindFirstChild("Jam")
    if Jam and Toggles.RemoveJamminMusic.Value then
        Jam.Volume = 0
        Globals.JamMuffle.Enabled = false
    end
end
-- ════════════════════════════════════════════════════════════════
-- PART 5: HandleObject, EntitySpawn, Prompts, AutoInteract, Unload, Init
-- ════════════════════════════════════════════════════════════════

Functions.HandleHidingTransparency = function(Model)
    local Parts = {}
    for _, Part in Model:GetDescendants() do
        if Part:IsA("BasePart") then
            Part:SetAttribute("Transparency_Old", Part.Transparency)
            table.insert(Parts, Part)
        end
        if Part.Name == "HiddenPlayer" then
            local HideConn = Part:GetPropertyChangedSignal("Value"):Connect(function()
                for _, P in Parts do
                    if P:GetAttribute("Transparency_Old") then
                        Services.TweenService:Create(P, TweenInfo.new(0.25, Enum.EasingStyle.Linear), {
                            Transparency = (Part.Value == Character and Toggles.TransparentHidingSpotsToggle.Value)
                                and Options.TransparentHidingSpotsSlider.Value
                                or P:GetAttribute("Transparency_Old")
                        }):Play()
                    end
                end
            end)
            table.insert(Connections, HideConn)
            Model.Destroying:Once(function()
                HideConn:Disconnect()
                local Pos = table.find(Connections, HideConn)
                if Pos then table.remove(Connections, Pos) end
            end)
        end
    end
end

Functions.HandleObject = function(Object)
    for _, Room in CurrentRooms:GetChildren() do
        if Object:IsDescendantOf(Room) then
            Object:SetAttribute("ParentRoom", tonumber(Room.Name))
            break
        end
        task.wait()
    end

    if Object.Parent == CurrentRooms then
        local FiredampVal = Object:GetAttribute("Firedamp")
        Object:SetAttribute("Firedamp_Old", FiredampVal ~= nil and FiredampVal or false)
        if Toggles.DisableFiredampEffect.Value then Object:SetAttribute("Firedamp", false) end
    end

    local Name = Object.Name

    if Name == "KeyObtain" then
        task.spawn(function()
            task.wait(0.5)
            if Object.Parent then
                if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Door Key", Color = Options.ObjectiveESPColor.Value }, true) end
                table.insert(Objects.Objectives, Object)
            end
        end)
    elseif Name == "ElectricalKeyObtain" then
        task.spawn(function()
            task.wait(0.5)
            if Object.Parent then
                if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Electrical Key", Color = Options.ObjectiveESPColor.Value }, true) end
                table.insert(Objects.Objectives, Object)
            end
        end)
    elseif Name == "TimerLever" then
        task.spawn(function()
            task.wait(0.5)
            if Object.Parent then
                Object:SetAttribute("AddTime", Object.TakeTimer.TextLabel.Text == "01:00" and 60 or 30)
                if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Time Lever [+" .. Object:GetAttribute("AddTime") .. "s]", Color = Options.ObjectiveESPColor.Value }, true) end
                Object:WaitForChild("Main").SoundToPlay.Played:Once(function()
                    Functions.RemoveESP(Object) Functions.BlacklistESP(Object)
                end)
                table.insert(Objects.Objectives, Object)
            end
        end)
    elseif Name == "Cellar" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Cellar", Color = Options.ObjectiveESPColor.Value }, true) end
        table.insert(Objects.Objectives, Object)
    elseif Name == "ArchivesFihTank" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Fih Tank", Color = Options.ObjectiveESPColor.Value }, true) end
        table.insert(Objects.Objectives, Object)
    elseif Name == "LiveHintBook" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Hint Book", Color = Options.ObjectiveESPColor.Value }, true) end
        table.insert(Objects.Objectives, Object)
    elseif Name == "LiveBreakerPolePickup" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Fuse Breaker", Color = Options.ObjectiveESPColor.Value }, true) end
        for _, Child in Object:GetChildren() do
            if Child.Name == "ActivateEventPrompt" and (Child.MaxActivationDistance == 5 or Child:GetAttribute("MaxActivationDistance_Old") == 5) then
                Child:Destroy()
            end
        end
        table.insert(Objects.Objectives, Object)
    elseif Name == "LibraryHintPaper" or Name == "PickupItem" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Hint Paper", Color = Options.ObjectiveESPColor.Value }, true) end
        table.insert(Objects.Objectives, Object)
    elseif Name == "MinesAnchor" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Anchor [" .. Object:WaitForChild("Sign").TextLabel.Text .. "]", Color = Options.ObjectiveESPColor.Value }, true) end
        Object:GetAttributeChangedSignal("Activated"):Once(function() Functions.RemoveESP(Object) Functions.BlacklistESP(Object) end)
        table.insert(Objects.Objectives, Object)
    elseif Name == "WaterPump" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object:WaitForChild("Wheel"), Text = "Water Pump", Color = Options.ObjectiveESPColor.Value }, true) end
        Object:WaitForChild("Wheel").Sound.Played:Once(function()
            Object:SetAttribute("RushHub_Completed", true)
            Functions.RemoveESP(Object.Wheel) Functions.BlacklistESP(Object.Wheel)
        end)
        table.insert(Objects.Objectives, Object)
    elseif Name == "CringlePresent" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Present", Color = Options.ObjectiveESPColor.Value }, true) end
        Object:WaitForChild("ToolProp").Highlight:Destroy()
        table.insert(Objects.Objectives, Object)
    elseif Name == "LeverForGate" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Gate Lever", Color = Options.ObjectiveESPColor.Value }, true) end
        Object:WaitForChild("Main").SoundToPlay.Played:Once(function() Functions.RemoveESP(Object) Functions.BlacklistESP(Object) end)
        table.insert(Objects.Objectives, Object)
    elseif Name == "VineGuillotine" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object.Lever, Text = "Vine Lever", Color = Options.ObjectiveESPColor.Value }, true) end
        Object.Lever:WaitForChild("ActivateEventPrompt"):GetAttributeChangedSignal("Interactions"):Once(function() Functions.RemoveESP(Object) Functions.BlacklistESP(Object) end)
        table.insert(Objects.Objectives, Object)
    elseif Name == "MandrakeLive" then
        if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Mandrake Hole"] then Functions.AddESP({ Object = Object.Hole, Text = "Mandrake Hole", Color = Options.EntityESPColor.Value }, true) end
        table.insert(Objects.Entities, Object.Hole)
    elseif Name == "MinesGenerator" then
        task.spawn(function()
            task.wait(0.75)
            if Object.Parent then
                if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Generator", Color = Options.ObjectiveESPColor.Value }, true) end
                Object:WaitForChild("Lever").Sound.Played:Once(function() Functions.RemoveESP(Object) Functions.BlacklistESP(Object) end)
                table.insert(Objects.Objectives, Object)
            end
        end)
    elseif Name == "FuseObtain" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Generator Fuse", Color = Options.ObjectiveESPColor.Value }, true) end
        Object:WaitForChild("Hitbox").FuseModel:GetPropertyChangedSignal("LocalTransparencyModifier"):Once(function() Functions.RemoveESP(Object) Functions.BlacklistESP(Object) end)
        table.insert(Objects.Objectives, Object)
    elseif Name == "MinesGateButton" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Gate Button", Color = Options.ObjectiveESPColor.Value }, true) end
        Object.Parent:WaitForChild("MinesGate").Main.SoundOpen.Played:Once(function() Functions.RemoveESP(Object) Functions.BlacklistESP(Object) end)
        table.insert(Objects.Objectives, Object)
    elseif Name == "GardenGateButton" then
        if Toggles.ObjectiveESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Gate Button", Color = Options.ObjectiveESPColor.Value }, true) end
        Object.Parent:WaitForChild("GardenGate").Collision.Sound.Played:Once(function() Functions.RemoveESP(Object) Functions.BlacklistESP(Object) end)
        table.insert(Objects.Objectives, Object)
    elseif Name == "Ladder" then
        if Toggles.LadderESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Ladder", Color = Options.LadderESPColor.Value }, true) end
        table.insert(Objects.Ladders, Object)
    elseif Name == "Door" and Object.Parent and tonumber(Object.Parent.Name) then
        local DoorParts = {}
        for _, Child in Object:GetChildren() do
            if Child.Name == "Door" and Child:IsA("BasePart") then table.insert(DoorParts, Child) end
        end
        if #DoorParts == 2 then
            local HighlightModel = Instance.new("Model", Object)
            HighlightModel.Name = "HighlightModel"
            Instance.new("Humanoid", HighlightModel).Name = "HighlightHumanoid"
            HighlightModel:SetAttribute("ParentRoom", tonumber(Object.Parent.Name))
            for _, DoorPart in DoorParts do
                local HP = Instance.new("Part", HighlightModel)
                HP.Transparency = 0.999 HP.Size = DoorPart.Size HP.CanCollide = false
                HP.CFrame = DoorPart.CFrame HP.Name = "HighlightPart" HP.Material = Enum.Material.Plastic
                HP:SetAttribute("ParentRoom", tonumber(Object.Parent.Name))
                local W = Instance.new("WeldConstraint", HP) W.Part0 = HP W.Part1 = DoorPart W.Enabled = true
            end
            table.insert(Objects.Doors, HighlightModel)
            if Toggles.DoorESPToggle.Value then Functions.AddESP({ Object = HighlightModel, Text = "Door " .. Functions.GetDoorNumber(Object), Color = Options.DoorESPColor.Value }, true) end
        else
            local Root = Object:WaitForChild("Door", 9e9)
            local HP = Instance.new("Part", Object)
            HP.Transparency = 0.999 HP.Size = Root.Size HP.CanCollide = false
            HP.CFrame = Root.CFrame HP.Name = "HighlightPart" HP.Material = Enum.Material.Plastic
            HP:SetAttribute("ParentRoom", tonumber(Object.Parent.Name))
            local W = Instance.new("WeldConstraint", HP) W.Part0 = HP W.Part1 = Root W.Enabled = true
            Instance.new("Humanoid", Object).Name = "HighlightHumanoid"
            table.insert(Objects.Doors, HP)
            if Toggles.DoorESPToggle.Value then Functions.AddESP({ Object = HP, Text = "Door " .. Functions.GetDoorNumber(Object), Color = Options.DoorESPColor.Value }, true) end
        end

        local LastDoorFire = tick()
        local DoorConn = Services.RunService.Heartbeat:Connect(function()
            if Object:FindFirstChild("Door") and Object:FindFirstChild("ClientOpen") then
                if LocalPlayer:DistanceFromCharacter(Object.Door.Position) < 75
                    and tick() - LastDoorFire > 0.1
                    and (Toggles.DoorReachToggle.Value or Functions.GetMinecart()) then
                    Object.ClientOpen:FireServer()
                    LastDoorFire = tick()
                end
            end
        end)
        Object.Destroying:Once(function() DoorConn:Disconnect() end)
        Object:WaitForChild("Door"):WaitForChild("Open").Played:Once(function() DoorConn:Disconnect() end)
        table.insert(Connections, DoorConn)

    elseif Name == "PathLights" then
        local ObjectsToHighlight = {}
        local PLConn = Object.ChildAdded:Connect(function(Child) table.insert(ObjectsToHighlight, Child) end)
        for _, Child in Object:GetChildren() do table.insert(ObjectsToHighlight, Child) end

        local function CreateSeekNode(Light)
            if Light.name ~= "SeekGuidingLight" or Light:GetAttribute("Highlighted") then return end
            Light:SetAttribute("Highlighted", true)
            local NewNode = Instance.new("Part")
            NewNode.Size = Vector3.one NewNode.Transparency = 1 NewNode.Parent = Globals.SeekNodesFolder
            NewNode.Anchored = true NewNode.CFrame = Light.CFrame NewNode.CanCollide = false NewNode.Name = "SeekLightNode"
            local PrevNode2 = PreviousNode or NewNode
            PreviousNode = NewNode
            local Beam = Instance.new("Beam")
            Beam.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Options.ShowSeekPathColor.Value), ColorSequenceKeypoint.new(1, Options.ShowSeekPathColor.Value) })
            Beam.FaceCamera = true Beam.Width0 = 0.2 Beam.Width1 = 0.2 Beam.Brightness = 10
            Beam.LightInfluence = 0 Beam.LightEmission = 0 Beam.Enabled = true
            local Vis = Toggles.ShowSeekPathToggle.Value and 0 or 1
            Beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, Vis), NumberSequenceKeypoint.new(1, Vis) })
            Beam.Parent = Globals.SeekNodesFolder
            local A0 = Instance.new("Attachment", NewNode) local A1 = Instance.new("Attachment", PrevNode2)
            Beam.Attachment0 = A0 Beam.Attachment1 = A1
            table.insert(Objects.SeekHighlights, Beam)
        end

        task.spawn(function()
            while task.wait() do
                local Light = table.remove(ObjectsToHighlight, 1)
                if Light then CreateSeekNode(Light) end
            end
        end)

        table.insert(Connections, PLConn)
        table.insert(Objects.PathLights, Object)
        Object.Destroying:Once(function() PLConn:Disconnect() end)
    elseif Name == "SeekMovingNewClone" then
        local Connection = Object.Destroying:Connect(function()
            for _, Folder in pairs(Objects.PathLights) do Folder:ClearAllChildren() end
            Globals.SeekNodesFolder:ClearAllChildren()
        end)
        table.insert(Connections, Connection)
    elseif Name == "Bridge" then
        for _, Child in Object:GetChildren() do
            if Child.Name == "PlayerBarrier" and Child.Size.Y == 2.75 and (Child.Rotation.X == 0 or Child.Rotation.X == 180) then
                local NewBridge = Child:Clone()
                NewBridge.CFrame = NewBridge.CFrame * CFrame.new(0, 0, -5)
                NewBridge.Name = RushHub.ESPLibrary:GenerateRandomString()
                NewBridge.Size = Vector3.new(NewBridge.Size.X, NewBridge.Size.Y, 11)
                NewBridge.Parent = Object
                NewBridge.CanCollide = Toggles.BypassSeekObstructions.Value
                NewBridge.Color = Color3.fromRGB(0, 255, 255)
                NewBridge.Transparency = Toggles.BypassSeekObstructions.Value and 0 or 1
                NewBridge.Material = Enum.Material.ForceField
                table.insert(Objects.SeekBridges, NewBridge)
            end
            task.wait()
        end
    elseif Name == "MinecartRig" then
        Globals.Minecart = Object
    elseif Name == "RunnerNodes" then
        local function IsBehind(Part1, Part2)
            local P1 = (Part1.CFrame + Part1.CFrame.LookVector).Position
            local P2 = (Part1.CFrame + Part1.CFrame.LookVector * -1).Position
            return (P1 - Part2.Position).Magnitude > (P2 - Part2.Position).Magnitude
        end
        local function GetDirection(Part1, Part2)
            local RightDist = Part1.CFrame.RightVector:Dot(Part1.Position - Part2.Position)
            if RightDist > 0.5 then return IsBehind(Part1, Part2) and "Right" or "Left" end
            if RightDist < -0.5 then return IsBehind(Part1, Part2) and "Left" or "Right" end
            return "Straight"
        end
        local function GetClosestNode(Node)
            local Best, BestDist = nil, math.huge
            local NodeID2 = tonumber(Node.Name:split("MinecartNode")[2])
            for _, OtherNode in Object:GetChildren() do
                local OtherID = tonumber(OtherNode.Name:split("MinecartNode")[2])
                if OtherNode ~= Node and OtherID and NodeID2 and OtherID > NodeID2 then
                    local D = (Node.Position - OtherNode.Position).Magnitude
                    if D < BestDist and OtherNode:GetAttribute("DistanceBlacklist") ~= true then BestDist = D Best = OtherNode end
                end
            end
            return Best
        end
        for _, Node in Object:GetChildren() do
            local NodeID = tonumber(Node.Name:split("MinecartNode")[2])
            if Node:GetAttribute("DeathType") then Node:SetAttribute("DistanceBlacklist", true) end
            for I = 1, 20 do
                local NextNode = NodeID and Object:FindFirstChild("MinecartNode" .. NodeID + I)
                if NextNode and NextNode:GetAttribute("DeathType") ~= nil then Node:SetAttribute("DistanceBlacklist", true) end
            end
            local PrevNode3 = NodeID and Object:FindFirstChild("MinecartNode" .. NodeID - 1)
            if PrevNode3 and PrevNode3:GetAttribute("ForceConnect") then Node:SetAttribute("DistanceBlacklist", nil) end
            task.wait()
        end
        for _, Node in Object:GetChildren() do
            if Node:GetAttribute("ForceConnect") then
                local NextNode = GetClosestNode(Node)
                if NextNode then
                    Node:SetAttribute("Turn", GetDirection(Node, NextNode))
                    table.insert(Objects.SeekNodes, Node)
                end
            end
            task.wait()
        end
    elseif Name == "EyestalkEndCutscene" then
        Object.Name = "_EyestalkEndCutscene"
    elseif Name == "DuckBoard" then
        table.insert(Objects.SeekDuckBoards, Object)
    elseif HidingSpotLabels[Name] or string.find(string.lower(Name), "hidingspot") then
        local Label = HidingSpotLabels[Name] or (string.find(string.lower(Name), "hidingspot") and "Hiding Spot" or nil)
        if Label and Toggles.HidingSpotESPToggle.Value then Functions.AddESP({ Object = Object, Text = Label, Color = Options.HidingSpotESPColor.Value }, true) end
        Functions.HandleHidingTransparency(Object)
        table.insert(Objects.HidingSpots, Object)
    elseif Object:FindFirstChild("HidingPrompt") or Object:FindFirstChild("HidePrompt") then
        Functions.HandleHidingTransparency(Object)
        table.insert(Objects.HidingSpots, Object)
    elseif Name == "Lava" then
        if Toggles.BypassKillbricks.Value then Object.CanTouch = false end
        table.insert(Objects.Obstructions, Object)
    elseif Name == "ScaryWall" then
        for _, Part in Object:GetDescendants() do
            if Part:IsA("BasePart") then
                Part.CanTouch = not Toggles.BypassSeekingWall.Value
                Part.CanCollide = not Toggles.BypassSeekingWall.Value
                local C1 = Part:GetPropertyChangedSignal("CanTouch"):Connect(function()
                    if Part.CanTouch == Toggles.BypassSeekingWall.Value then Part.CanTouch = not Toggles.BypassSeekingWall.Value end
                end)
                local C2 = Part:GetPropertyChangedSignal("CanCollide"):Connect(function()
                    if Part.CanCollide == Toggles.BypassSeekingWall.Value then Part.CanCollide = not Toggles.BypassSeekingWall.Value end
                end)
                table.insert(Connections, C1) table.insert(Connections, C2)
            end
        end
        table.insert(Objects.Obstructions, Object)
    elseif Name == "ChestBox" or Name == "ChestBoxLocked" then
        if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = Object:GetAttribute("Locked") and "Locked Chest" or "Chest", Color = Options.ChestESPColor.Value }, true) end
        table.insert(Objects.Chests, Object)
    elseif Name == "Toolbox" or Name == "Toolbox_Locked" then
        if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = Object:GetAttribute("Locked") and "Locked Toolbox" or "Toolbox", Color = Options.ChestESPColor.Value }, true) end
        table.insert(Objects.Chests, Object)
    elseif Name == "Chest_Vine" then
        if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Vine Chest", Color = Options.ChestESPColor.Value }, true) end
        table.insert(Objects.Chests, Object)
    elseif Name == "Toolshed_Small" then
        if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Toolshed", Color = Options.ChestESPColor.Value }, true) end
        table.insert(Objects.Chests, Object)
    elseif Name == "Locker_Small_Locked" then
        if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Locked Item Locker", Color = Options.ChestESPColor.Value }, true) end
        table.insert(Objects.Chests, Object)
    elseif Name == "MouseHole" then
        if Toggles.ChestESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Mouse", Color = Options.ChestESPColor.Value }, true) end
        table.insert(Objects.Chests, Object)
    elseif ItemNames[Name] and Object:FindFirstChild("ModulePrompt") then
        if Toggles.ItemESPToggle.Value then Functions.AddESP({ Object = Object, Text = ItemNames[Name], Color = Options.ItemESPColor.Value }, Object:GetAttribute("ParentRoom") ~= nil) end
        if Name == "LotusHolder" or Name == "LotusPetalPickup" then
            Object.Handle:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
                RushHub.ESPLibrary:RemoveESP(Object) Functions.BlacklistESP(Object)
            end)
        end
        if Toggles.NotifyItemsToggle.Value and Options.NotifyItemList.Value[ItemNames[Name]] and Object.Parent.Name ~= "Drops" then
            if Toggles.NotifyItemsShowDistance.Value then
                Functions.Notify({ Title = "Item '" .. ItemNames[Name] .. "' has spawned.", Body = "It is '" .. math.round(LocalPlayer:DistanceFromCharacter(Object.PrimaryPart.Position)) .. "' studs away from you." })
            else
                Functions.Notify({ Title = "Item '" .. ItemNames[Name] .. "' has spawned."})
            end
        end
        table.insert(Objects.Items, Object)
    elseif Name == "Green_Herb" then
        if Toggles.ItemESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Green Herb", Color = Options.ItemESPColor.Value }, true) end
        table.insert(Objects.Items, Object)
    elseif Name == "GoldPile" and Object:GetAttribute("GoldValue") then
        if Toggles.CurrencyESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Gold Pile [" .. Object:GetAttribute("GoldValue") .. "]", Color = Options.CurrencyESPColor.Value }, true) end
        table.insert(Objects.Currency, Object)
    elseif Name == "StardustPickup" then
        if Toggles.CurrencyESPToggle.Value then Functions.AddESP({ Object = Object, Text = "Stardust Pile", Color = Options.CurrencyESPColor.Value }, true) end
        table.insert(Objects.Currency, Object)
    elseif Name == "GiggleCeiling" then
        if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Giggle"] then Functions.AddESP({ Object = Object, Text = "Giggle", Color = Options.EntityESPColor.Value }, true) end
        if Toggles.BypassGiggle.Value then Object:WaitForChild("Hitbox").CanTouch = false end
        table.insert(Objects.Entities, Object)
    elseif Name == "GloomPile" then
        if Toggles.BypassGloombatEggs.Value then
            for _, Part in Object:GetDescendants() do if Part:IsA("BasePart") then Part.CanTouch = false end end
        end
        local Connection = Object.DescendantAdded:Connect(function(Part) if Part:IsA("BasePart") then Part.CanTouch = false end end)
        if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Gloombat Eggs"] then
            Functions.AddESP({ Object = Object, Text = "Gloombat Eggs", Color = Options.EntityESPColor.Value })
        end
        table.insert(Connections, Connection) table.insert(Objects.Entities, Object)
    elseif Name == "TriggerEventCollision" and Functions.CheckCompatability({"firetouchinterest"}) then
        if (Floor == "Fools" or Floor == "OldHotel") and Toggles.RemoveSeekTrigger.Value then
            task.spawn(function()
                while Object:IsDescendantOf(game) do
                    for _, Part in Object:GetChildren() do
                        if Part:IsA("BasePart") then
                            RushHub.Environment.firetouchinterest(RootPart, Part, 0) task.wait()
                            RushHub.Environment.firetouchinterest(RootPart, Part, 1)
                        end
                    end
                    task.wait()
                end
            end)
        end
        table.insert(Objects.EventTriggers, Object)
    elseif Name == "DoorFake" or Name == "FakeDoor" then
        if Object.Parent and Object:FindFirstChild("Hidden") then
            if Toggles.BypassDupe.Value then
                Object:WaitForChild("Hidden").CanTouch = false
                local Lock = Object:FindFirstChild("Lock")
                if Lock and Lock:FindFirstChild("UnlockPrompt") then Lock.UnlockPrompt.Enabled = false end
            end
            if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Dupe"] then
                Functions.AddESP({ Object = Object, Text = "Dupe", Color = Options.EntityESPColor.Value }, true)
            end
            table.insert(Objects.Entities, Object)
        end
    elseif Name == "SideroomSpace" then
        if Toggles.BypassVacuum.Value then
            Object:WaitForChild("Collision").CanCollide = true
            Object:WaitForChild("Collision").CanTouch = false
        end
        table.insert(Objects.Entities, Object)
    elseif Name == "Snare" then
        if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Snare"] then Functions.AddESP({ Object = Object, Text = "Snare", Color = Options.EntityESPColor.Value }, true) end
        for _, Part in Object:GetDescendants() do if Part:IsA("BasePart") then Part.CanTouch = not Toggles.BypassSnare.Value end end
        local Connection = Object.DescendantAdded:Connect(function(Part) if Part:IsA("BasePart") then Part.CanTouch = not Toggles.BypassSnare.Value end end)
        table.insert(Connections, Connection) table.insert(Objects.Entities, Object)
        if Object:FindFirstChild("Snare") then
            Object:WaitForChild("Snare"):WaitForChild("Roots").Transparency = 1
            Object:WaitForChild("Snare"):WaitForChild("SnareBase").Transparency = 1
        end
        if Object:FindFirstChild("Void") then
            Object.Void.Transparency = 0 Object.Void.Color = Color3.fromRGB(76, 67, 55)
        end
    elseif Name == "Seek_Arm" or Name == "ChandelierObstruction" then
        for _, Part in Object:GetDescendants() do
            if Part:IsA("BasePart") then
                Part.CanTouch = not Toggles.BypassSeekObstructions.Value
                table.insert(Objects.SeekObstructions, Part)
            end
        end
    elseif Name == "SeekFloodline" then
        Object.CanCollide = Toggles.BypassSeekObstructions.Value
        local FloodConn = Object:GetPropertyChangedSignal("CanCollide"):Connect(function()
            if Object.CanCollide ~= Toggles.BypassSeekObstructions.Value then Object.CanCollide = Toggles.BypassSeekObstructions.Value end
        end)
        Object.Destroying:Once(function() FloodConn:Disconnect() end)
        table.insert(Objects.SeekObstructions, Object)
    elseif Object:GetAttribute("RawName") and Object:GetAttribute("RawName"):find("Halt") or Object:GetAttribute("Shade") == true then
        if Toggles.NotifyEntities.Value and Options.EntityList.Value["Halt"] then
            Functions.Notify({ Title = "Entity 'Halt' will spawn in the next room.", Image = EntityIcons["Halt"] })
            if Toggles.EntityChatToggle.Value then Functions.SendChat("Halt next room!") end
        end
        local HaltLogConn
        HaltLogConn = Services.LogService.MessageOut:Connect(function(Message)
            if Message == "client teleporting" then
                if Globals.AnticheatDisabled then
                    Globals.AnticheatDisabled = false
                    Functions.Notify({ Title = "The anticheat has been re-enabled.", Body = "Interact with a ladder to disable it again." })
                end
                HaltLogConn:Disconnect()
            end
        end)
    elseif Name == "BananaPeel" then
        if Toggles.BypassBanana.Value then Object.CanTouch = false end
        table.insert(Objects.Entities, Object)
    elseif Name == "JeffTheKiller" then
        if Toggles.BypassJeff.Value then
            for _, Part in Object:GetDescendants() do
                if Part:IsA("BasePart") then Part.CanCollide = false Part.CanTouch = false end
            end
            Object:WaitForChild("Humanoid").Health = 0
        end
    elseif Name == "GrumbleRig" then
        if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Grumble"] then Functions.AddESP({ Object = Object, Text = "Grumble", Color = Options.EntityESPColor.Value }, true) end
        table.insert(Objects.Entities, Object)
    elseif Name == "LiveEntityBramble" then
        if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Bramble"] then Functions.AddESP({ Object = Object, Text = "Bramble", Color = Options.EntityESPColor.Value }, true) end
        table.insert(Objects.Entities, Object)
    elseif Name == "Groundskeeper" then
        if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Groundskeeper"] then Functions.AddESP({ Object = Object, Text = "Groundskeeper", Color = Options.EntityESPColor.Value }, true) end
        if Toggles.NotifyEntities.Value and Options.EntityList.Value["Groundskeeper"] then
            local ED = Entities["Groundskeeper"]
            Functions.Notify({ Title = ED.NotifyMessage.Title, Body = ED.NotifyMessage.Body, Image = EntityIcons["Groundskeeper"] })
        end
        table.insert(Objects.Entities, Object)
    elseif Name == "Figure" or Name == "FigureRig" or Name == "FigureRagdoll" then
        for _, Part in Object:GetDescendants() do if Part:IsA("BasePart") then Part.CanTouch = false end end
        if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value["Figure"] then Functions.AddESP({ Object = Object, Text = "Figure", Color = Options.EntityESPColor.Value }, true) end
        table.insert(Objects.Entities, Object)
        if Toggles.RemoveFigure.Value and Functions.CheckCompatability({"isnetworkowner"}) then
            if Floor == "Mines" then
                for _, Part in Object:GetDescendants() do
                    if Part:IsA("BasePart") then
                        task.spawn(function()
                            if RushHub.Environment.isnetworkowner(Part) then Part.Position = Vector3.new(-49999, -49999, -49999) end
                        end)
                    end
                end
            elseif Floor == "OldHotel" or Floor == "Fools" then
                CurrentRooms.ChildAdded:Wait()
                for _, Part in Object:GetDescendants() do
                    if Part:IsA("BasePart") then
                        Part.CanCollide = false
                        task.spawn(function()
                            while RushHub.Environment.isnetworkowner(Part) do
                                Part.Position = Vector3.new(math.random(-29999,29999), math.random(-29999,29999), math.random(-29999,29999))
                                task.wait()
                            end
                        end)
                    end
                end
            end
        end
    elseif (Name == "ThingToOpen" or Name == "MovingDoor") and (Floor == "Fools" or Floor == "OldHotel")
        or Name == "Wax_Door" and Floor == "Fools" then
        Object:SetAttribute("OriginalPosition", Object:GetPivot())
        local ToggleMap = { ThingToOpen = "RemoveBasementGate", MovingDoor = "RemovePaintingsDoor", Wax_Door = "RemoveSkeletonDoor" }
        if ToggleMap[Name] and Toggles[ToggleMap[Name]].Value then Object:PivotTo(CFrame.new(-10000, -10000, -10000)) end
        table.insert(Objects.Obstructions, Object)
    elseif Name == "ElevatorBreaker" then
        if Toggles.AutoBreakerBox.Value and not Globals.BreakerBoxNotified then
            Functions.Notify({ Title = "Interact with the breaker box.", Body = "It will be automatically solved." })
            Globals.BreakerBoxNotified = true
        end
        Connections.BreakerConnection = Object:WaitForChild("SurfaceGui").Frame.Code:GetPropertyChangedSignal("Text"):Connect(function()
            if Toggles.AutoBreakerBox.Value then
                if not Globals.BreakerBoxStartNotified and (Floor == "Fools" or Floor == "OldHotel") then
                    Functions.Notify({ Title = "Attempting to solve the breaker box.", Body = "Please wait." })
                    Globals.BreakerBoxStartNotified = true
                end
                RemotesFolder.EBF:FireServer()
            end
            Globals.BreakerBoxInteracted = true
        end)
    elseif Name == "ElevatorCar" then
        local ElevConn = Object.DescendantAdded:Connect(function(Desc)
            if Toggles.AutoBreakerBox.Value and Desc.Name == "TouchInterest" and not Globals.BreakerBoxFinishedNotified then
                Functions.Notify({ Title = "Successfully solved the breaker box.", Body = "Try going to the elevator!" })
                Globals.BreakerBoxFinishedNotified = true
            end
        end)
        Object.Destroying:Once(function() ElevConn:Disconnect() end)
    elseif Object.ClassName == "ProximityPrompt" and not Object:GetAttribute("FakePrompt") then
        if Object:HasTag("DisableWhenEnabledOnClient") then Object:RemoveTag("DisableWhenEnabledOnClient") end
        Object:SetAttribute("HoldDuration_Old", Object.HoldDuration)
        Object:SetAttribute("RequiresLineOfSight_Old", Object.RequiresLineOfSight)
        Object:SetAttribute("MaxActivationDistance_Old", Object.MaxActivationDistance)
        if Toggles.InstantPrompts.Value then Object.HoldDuration = 0 end
        if Toggles.PromptClip.Value then Object.RequiresLineOfSight = false end
        Object.MaxActivationDistance = Object:GetAttribute("MaxActivationDistance_Old") * Options.PromptReachSlider.Value

        local LockPromptNames = { UnlockPrompt=true, SkullPrompt=true, LockPrompt=true, ThingToEnable=true, FusesPrompt=true }

        if Functions.CheckCompatability({"fireproximityprompt"}) and Floor ~= "OldHotel" and Floor ~= "Fools" then
            local IsLockPrompt = LockPromptNames[Object.Name]
                or (Object.Parent and Object.Parent:GetAttribute("Locked") == true)
                or (Object.Parent and Object.Parent.Parent and Object.Parent.Parent.Name == "Locker_Small_Locked" and Object.Name == "ActivateEventPrompt")

            if IsLockPrompt then
                local FakePrompt = Object:Clone()
                FakePrompt:SetAttribute("FakePrompt", true)
                task.wait()
                FakePrompt.Parent = Object.Parent
                FakePrompt:SetAttribute("HoldDuration_Old", Object:GetAttribute("HoldDuration_Old"))
                FakePrompt:SetAttribute("RequiresLineOfSight_Old", Object:GetAttribute("RequiresLineOfSight_Old"))
                FakePrompt:SetAttribute("MaxActivationDistance_Old", Object:GetAttribute("MaxActivationDistance_Old"))
                FakePrompt.HoldDuration = Object.HoldDuration
                FakePrompt.RequiresLineOfSight = Object.RequiresLineOfSight
                FakePrompt.MaxActivationDistance = Object.MaxActivationDistance
                if Toggles.InstantPrompts.Value then FakePrompt.HoldDuration = 0 end
                if Toggles.PromptClip.Value then FakePrompt.RequiresLineOfSight = false end
                FakePrompt.MaxActivationDistance = FakePrompt:GetAttribute("MaxActivationDistance_Old") * Options.PromptReachSlider.Value
                FakePrompts[FakePrompt] = Object
                pcall(function() Object.Parent = Globals.PromptContainer end)
                local FPEnabledConn = Object:GetPropertyChangedSignal("Enabled"):Connect(function() FakePrompt.Enabled = Object.Enabled end)
                Object:GetPropertyChangedSignal("ActionText"):Once(function()
                    Object.Parent = FakePrompt.Parent FakePrompt:Destroy() FPEnabledConn:Disconnect()
                end)
                Object.Destroying:Once(function() FakePrompt:Destroy() FPEnabledConn:Disconnect() end)
                table.insert(Connections, FPEnabledConn)
                table.insert(Objects.Prompts, FakePrompt)
                FakePrompt.Enabled = false task.wait() FakePrompt.Enabled = Object.Enabled
            end
        end
        table.insert(Objects.Prompts, Object)
    elseif Name == "Padlock" then
        local PadlockConn = Services.RunService.Heartbeat:Connect(function()
            if Object.PrimaryPart then
                local Distance = LocalPlayer:DistanceFromCharacter(Object.PrimaryPart.Position)
                if Toggles.AutoUnlockPadlockToggle.Value then
                    local Code = Functions.GetLibraryCode()
                    if Code and tonumber(Code) and Distance < Options.AutoUnlockPadlockSlider.Value then
                        RemotesFolder.PL:FireServer(Code)
                    end
                end
                if Toggles.AutoLibraryGuessCode.Value and LatestRoom.Value == 50 then
                    local Code = Functions.GetRandomCode()
                    if Code then RemotesFolder.PL:FireServer(Code) end
                end
            end
        end)
        Object.Destroying:Once(function() PadlockConn:Disconnect() end)
    end
end

-- ════════════════════════════════════════════════════════════════
-- PROMPT ANIMATION FIXER
-- ════════════════════════════════════════════════════════════════
Connections.PromptAnimationFixer1 = Services.ProximityPromptService.PromptButtonHoldBegan:Connect(function(Object)
    if not Object:GetAttribute("FakePrompt") then return end
    local ToolNames = { "Lockpick","Shears","SkeletonKey","Key","GeneratorFuse","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
    local AnimateToolNames = { "Lockpick","Shears","SkeletonKey","Key","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
    local Tool
    for _, N in ToolNames do Tool = Character:FindFirstChild(N) if Tool then break end end
    local Prompt = Object
    local LockPromptNames = { UnlockPrompt=true, SkullPrompt=true, LockPrompt=true, ThingToEnable=true, FusesPrompt=true }
    local IsLockPrompt = LockPromptNames[Object.Name]
        or (Object.Parent and Object.Parent:GetAttribute("Locked") == true)
        or (Object.Parent and Object.Parent.Parent and Object.Parent.Parent.Name == "Locker_Small_Locked" and Object.Name == "ActivateEventPrompt")
    if IsLockPrompt then
        if Options.AutoInteractIgnoreList.Value["Locks"] then return end
        local KeyItems = { "Key","GeneratorFuse","KeyBackdoor","KeyElectrical","KeyIron","Lockpick","SkeletonKey","Shears","Multitool" }
        local OffhandKeyItems = { "Key","GeneratorFuse","KeyElectrical","KeyIron" }
        local HasKey = false
        for _, K in KeyItems do if Functions.HasItem(K, true) then HasKey = true break end end
        for _, K in OffhandKeyItems do if Functions.HasItem(K) then HasKey = true break end end
        if not HasKey then return end
    end
    if Prompt.Parent.Name == "CuttableVines" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true)
        or Prompt.Parent.Name == "Chest_Vine" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true)
        or Prompt.Parent.Name == "Cellar" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) then return end
    if Prompt.Parent.Name == "SkullLock" and not Functions.HasItem("SkeletonKey", true) then return end
    if Prompt.Parent.Name == "Lock1" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true)
        or Prompt.Parent.Name == "Lock2" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true) then return end
    if Functions.HasItem("Shears", true) and IsLockPrompt and Prompt.Parent.Name ~= "CuttableVines" and Prompt.Parent.Name ~= "Chest_Vine" and Prompt.Parent.Name ~= "Cellar" then return end
    if Tool and table.find(AnimateToolNames, Tool.Name) and Globals.UseAnimation then
        Globals.UseAnimationBreak:Stop() Globals.UseAnimation:Stop() Globals.UseAnimation:Play()
        if Tool.Name == "Shears" then Tool:WaitForChild("Handle"):WaitForChild("sound_prompt"):Play() end
    end
end)

-- ════════════════════════════════════════════════════════════════
-- OBJECT QUEUE
-- ════════════════════════════════════════════════════════════════
Globals.ObjectQueue = {}
local AllowedInstances = {
    Lava=true, GoldPile=true, KeyObtain=true, Drakobloxxer=true, FuseObtain=true,
    MinesGenerator=true, JeffTheKiller=true, Snare=true, FakeDoor=true, DoorFake=true, SideroomSpace=true,
    ChestBox=true, ChestBoxLocked=true, Chest_Vine=true, Locker_Small_Locked=true, Toolbox=true,
    Toolbox_Locked=true, Wardrobe=true, ["Wardrobe-FOOLS26"]=true, Toolshed=true, Toolshed_Small=true,
    Bed=true, MinesAnchor=true, Double_Bed=true, RetroWardrobe=true, Backdoor_Wardrobe=true,
    Rooms_Locker=true, Rooms_Locker_Fridge=true, Locker_Large=true, FigureRig=true, FigureRagdoll=true,
    TimerLever=true, Lever=true, Seek_Arm=true, ChandelierObstruction=true, ScaryWall=true, Ladder=true,
    CircularVent=true, Dumpster=true, SquareGrate=true, TriggerEventCollision=true, GrumbleRig=true,
    GiggleCeiling=true, MinesGateButton=true, ElectricalKeyObtain=true, LibraryHintPaper=true,
    WaterPump=true, CringlePresent=true, Wheel=true, PickupItem=true, LiveHintBook=true,
    LiveBreakerPolePickup=true, LeverForGate=true, GloomPile=true, SeekFloodline=true, Door=true,
    Green_Herb=true, Bridge=true, MouseHole=true, BananaPeel=true, NannerPeel=true, PowerupPad=true,
    IndustrialGate=true, CollisionFloor=true, ElevatorCar=true, Wax_Door=true, ThingToOpen=true,
    MovingDoor=true, StardustPickup=true, Hole=true, Groundskeeper=true, MandrakeLive=true,
    GardenGateButton=true, LotusPetalPickup=true, VineGuillotine=true, LiveEntityBramble=true, ArchivesFihTank=true,
    RiftSpawn=true, ElevatorBreaker=true, RunnerNodes=true, PathLights=true, DuckBoard=true,
    Padlock=true, EyestalkEndCutscene=true, MinecartRig=true, SeekMovingNewClone=true, Cellar=true
}

Functions.QueueObject = function(Object)
    if TimeShowerClone and Object:IsDescendantOf(TimeShowerClone) then return end
    local IsHidingSpot = typeof(Object.Name) == "string" and string.find(string.lower(Object.Name), "hidingspot")
    if not AllowedInstances[Object.Name] and not IsHidingSpot and Object.ClassName ~= "ProximityPrompt" and Object.Parent ~= CurrentRooms and not ItemNames[Object.Name] then return end
    table.insert(Globals.ObjectQueue, Object)
end

Globals.QueueDone = true
Connections.QueueConnection = Services.RunService.RenderStepped:Connect(function()
    local Object = table.remove(Globals.ObjectQueue, 1)
    if Object then Functions.HandleObject(Object) end
end)

for _, Object in Services.Workspace:GetDescendants() do
    task.spawn(function() Functions.QueueObject(Object) end)
end

Connections.InstanceHandler = Services.Workspace.DescendantAdded:Connect(function(Object)
    Functions.QueueObject(Object)
end)

-- ════════════════════════════════════════════════════════════════
-- PLAYER HANDLERS
-- ════════════════════════════════════════════════════════════════
for _, Player in Services.Players:GetPlayers() do
    if Player ~= LocalPlayer then
        if Player.Character and Toggles.PlayerESPToggle.Value then
            Functions.AddESP({ Object = Player.Character, Text = Player.Name, Color = Options.PlayerESPColor.Value })
        end
        local CharConn = Player.CharacterAdded:Connect(function(NewCharacter)
            if Toggles.PlayerESPToggle.Value then
                Functions.AddESP({ Object = NewCharacter, Text = Player.Name, Color = Options.PlayerESPColor.Value })
            end
        end)
        local DeadConn = Player:GetAttributeChangedSignal("Alive"):Connect(function()
            if Player:GetAttribute("Alive") ~= true and Player.Character then Functions.RemoveESP(Player.Character) end
        end)
        table.insert(Connections, CharConn) table.insert(Connections, DeadConn)
        Player.Destroying:Once(function() CharConn:Disconnect() DeadConn:Disconnect() end)
    end
end

Connections.PlayerHandler = Services.Players.PlayerAdded:Connect(function(Player)
    if Player == LocalPlayer then return end
    if Player.Character and Toggles.PlayerESPToggle.Value then
        Functions.AddESP({ Object = Player.Character, Text = Player.Name, Color = Options.PlayerESPColor.Value })
    end
    local CharConn = Player.CharacterAdded:Connect(function(NewCharacter)
        if Toggles.PlayerESPToggle.Value then
            Functions.AddESP({ Object = NewCharacter, Text = Player.Name, Color = Options.PlayerESPColor.Value })
        end
    end)
    local DeadConn = Player:GetAttributeChangedSignal("Alive"):Connect(function()
        if Player:GetAttribute("Alive") ~= true and Player.Character then Functions.RemoveESP(Player.Character) end
    end)
    table.insert(Connections, CharConn) table.insert(Connections, DeadConn)
    Player.Destroying:Once(function() CharConn:Disconnect() DeadConn:Disconnect() end)
end)

-- ════════════════════════════════════════════════════════════════
-- PROMPT FIRING SYSTEM
-- ════════════════════════════════════════════════════════════════
local PromptsToFire = {}
local PromptCooldown = {}

Functions.FirePrompt      = RushHub.Environment.fireproximityprompt
Functions.ForceFirePrompt = RushHub.Environment.fireproximityprompt

if not Functions.FirePrompt then
    Functions.FirePrompt = function(Prompt)
        if not Prompt:IsA("ProximityPrompt") or PromptCooldown[Prompt] or table.find(PromptsToFire, Prompt) or not Camera then return end
        table.insert(PromptsToFire, Prompt)
    end
    Functions.ForceFirePrompt = Functions.FirePrompt

    task.spawn(function()
        while task.wait() do
            local Prompt = table.remove(PromptsToFire, 1)
            if not Prompt then continue end
            PromptCooldown[Prompt] = true
            local OldDist = Prompt.MaxActivationDistance
            local OldEnable = Prompt.Enabled
            local OldParent = Prompt.Parent
            local OldHold = Prompt.HoldDuration
            local OldLOS = Prompt.RequiresLineOfSight
            Prompt.MaxActivationDistance = 99999
            Prompt.Enabled = true
            Prompt.HoldDuration = 0
            Prompt.RequiresLineOfSight = false
            local TempPart = Instance.new("Part")
            TempPart.Parent = Services.Workspace
            TempPart.CanCollide = false TempPart.CanQuery = false TempPart.CanTouch = false
            TempPart.Anchored = true TempPart.Transparency = 1
            TempPart.Size = Vector3.new(0.001, 0.001, 0.001)
            TempPart.Position = Camera.CFrame:ToWorldSpace(CFrame.new(0, 0, -0.1)).Position
            if not Prompt or not OldParent then TempPart:Destroy() PromptCooldown[Prompt] = nil continue end
            pcall(function() Prompt.Parent = TempPart end)
            local Shown, Fired = false, false
            local ShownConn = Services.ProximityPromptService.PromptShown:Connect(function(P) if P == Prompt then Shown = true end end)
            local FiredConn = Prompt.Triggered:Connect(function() Fired = true end)
            local T1 = 0
            while not Shown and T1 < 5 do T1 += 1 task.wait() end
            local T2 = 0
            while not Fired and T2 < 5 do
                Prompt:InputHoldBegin() Prompt:InputHoldEnd() T2 += 1 task.wait()
            end
            Prompt.MaxActivationDistance = OldDist
            Prompt.Enabled = OldEnable
            Prompt.HoldDuration = OldHold
            Prompt.RequiresLineOfSight = OldLOS
            pcall(function() Prompt.Parent = OldParent end)
            task.wait()
            PromptCooldown[Prompt] = nil
            TempPart:Destroy()
            ShownConn:Disconnect()
            FiredConn:Disconnect()
        end
    end)
end

-- ════════════════════════════════════════════════════════════════
-- AUTO INTERACT
-- ════════════════════════════════════════════════════════════════
local AutoInteractBlacklist = {
    HidePrompt=true, RiftPrompt=true, StarRiftPrompt=true, InteractPrompt=true, ClimbPrompt=true,
    DonatePrompt=true, DialoguePrompt=true, RevivePrompt=true, EnterPrompt=true, AnimatePrompt=true,
    ToolEventPrompt=true, Prompt=true, PropPrompt=true
}

local TriggerDebounce = false

local function GetHidingSpotModel(Prompt)
    if not Prompt or not Prompt.Parent then return false end
    local Model = Prompt.Parent
    while Model and not Model:IsA("Model") do Model = Model.Parent end
    if not Model then return nil end
    local Name = string.lower(Model.Name)
    if not string.find(Name, "hidingspot") and not string.find(Name, "hiding_spot") then return nil end
    return Model
end

local function HasHidePrompt(Model)
    return Model and (Model:FindFirstChild("HidePrompt") or Model:FindFirstChild("HidingPrompt")) ~= nil
end

local function IsHidingSpotPrompt(Prompt)
    if not Prompt or not Prompt.Parent then return false end
    if Prompt.Name ~= "HidePrompt" and Prompt.Name ~= "HidingPrompt" then return false end
    return HasHidePrompt(GetHidingSpotModel(Prompt))
end

Functions.TriggerPrompt = function(Prompt)
    if not Prompt or not Prompt.Parent then return end
    if Character:GetAttribute("Hiding") == true then return end
    local HidingSpot = GetHidingSpotModel(Prompt)
    if HidingSpot and Prompt.Name ~= "InteractPrompt" then return end
    local IsHidingSpotInteractPrompt = HidingSpot and Prompt.Name == "InteractPrompt"
    if AutoInteractBlacklist[Prompt.Name] and not IsHidingSpotPrompt(Prompt) and not IsHidingSpotInteractPrompt then return end
    if (Prompt.Name == "HidePrompt" or Prompt.Name == "HidingPrompt") and not IsHidingSpotPrompt(Prompt) then return end
    if (Prompt.Name == "HidePrompt" or Prompt.Name == "HidingPrompt" or IsHidingSpotPrompt(Prompt)) then
        if not Toggles.AutoClosetToggle.Value then return end
        local Entity = Functions.GetNearestEntity(true, Options.AutoClosetEntityList.Value)
        if not Entity then return end
        local EntityDistance = LocalPlayer:DistanceFromCharacter(Entity.PrimaryPart.Position)
        if EntityDistance > (EntityDistances[Entity.Name] or 150) then return end
    end
    if TriggerDebounce then return end

    local ParentItem = Functions.HasItem(Prompt.Parent.Name)
    if ParentItem and ParentItem:GetAttribute("Durability") and ParentItem:GetAttribute("DurabilityMax")
        and ParentItem:GetAttribute("Durability") >= ParentItem:GetAttribute("DurabilityMax") then return end

    local LockPromptNames = { UnlockPrompt=true, SkullPrompt=true, LockPrompt=true, ThingToEnable=true, FusesPrompt=true }
    local IsLockPrompt = LockPromptNames[Prompt.Name]
        or (Prompt.Parent and Prompt.Parent:GetAttribute("Locked") == true)
        or (Prompt.Parent and Prompt.Parent.Parent and Prompt.Parent.Parent.Name == "Locker_Small_Locked" and Prompt.Name == "ActivateEventPrompt")

    if IsLockPrompt then
        if Options.AutoInteractIgnoreList.Value["Locks"] then return end
        local KeyItems = { "Key","GeneratorFuse","KeyBackdoor","KeyElectrical","KeyIron","Lockpick","SkeletonKey","Shears","Multitool" }
        local OffhandKeyItems = { "Key","GeneratorFuse","KeyElectrical","KeyIron" }
        local HasKey = false
        for _, K in KeyItems do if Functions.HasItem(K, true) then HasKey = true break end end
        for _, K in OffhandKeyItems do if Functions.HasItem(K) then HasKey = true break end end
        if not HasKey then return end
    end

    if Prompt.Parent.Name == "CuttableVines" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true)
        or Prompt.Parent.Name == "Chest_Vine" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true)
        or Prompt.Parent.Name == "Cellar" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) then return end
    if Prompt.Parent.Name == "SkullLock" and not Functions.HasItem("SkeletonKey", true) then return end
    if Prompt.Parent.Name == "Lock1" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true)
        or Prompt.Parent.Name == "Lock2" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true) then return end
    if Functions.HasItem("Shears", true) and IsLockPrompt and Prompt.Parent.Name ~= "CuttableVines" and Prompt.Parent.Name ~= "Chest_Vine" and Prompt.Parent.Name ~= "Cellar" then return end

    if Prompt.Parent.Name == "GlitchCube" and Options.AutoInteractIgnoreList.Value["Glitch Fragments"] then return end
    if (Prompt.Parent.Name == "KeyObtain" and (Functions.HasItem("Key") or Functions.HasItem("KeyBackdoor")))
        or (Prompt.Parent.Name == "ElectricalKeyObtain" and Functions.HasItem("KeyElectrical")) then return end
    if Prompt:IsDescendantOf(Drops) and Options.AutoInteractIgnoreList.Value["Dropped Items"] then return end
    if Prompt.Parent.Name == "TrackLever" then return end
    if Prompt.Name == "ActivateEventPrompt" and (Prompt.ActionText == "Close"
        or Prompt.Parent.Name == "ElevatorBreaker"
        or (Prompt.Parent.Parent and Prompt.Parent.Parent.Name == "IndustrialGate")) then return end
    if Prompt.Name == "ActivateEventPrompt" and (Prompt.Parent.Name == "Padlock" or Prompt.Parent.Name == "MinesAnchor") then return end
    if Prompt.Parent.Name == "LeverForGate" and Prompt:GetAttribute("Interactions") then return end
    if Prompt.Parent.Parent and (Prompt.Parent.Parent.Name == "DoorFake" or Prompt.Parent.Parent.Name == "FakeDoor") then return end
    if Prompt.Parent:GetAttribute("JeffShop") and Options.AutoInteractIgnoreList.Value["Jeff Items"] then return end
    if Prompt:GetAttribute("AutoInteractIgnore") then return end
    if Prompt.Name == "PushPrompt" and Options.AutoInteractIgnoreList.Value["Minecarts"] then return end
    if (Prompt.Parent.Name == "GoldPile" or Prompt.Parent.Name == "StardustPickup") and Options.AutoInteractIgnoreList.Value["Currency"] then return end

    if Prompt.Parent.Name == "Bandage" then
        local BPack = Functions.HasItem("BandagePack")
        if Humanoid.Health >= Humanoid.MaxHealth and not BPack then return end
        if BPack and BPack:GetAttribute("Durability") >= BPack:GetAttribute("DurabilityMax") then return end
    end

    if Prompt.Parent.Name == "Battery" then
        local Tool = Character:FindFirstChildOfClass("Tool")
        local BPack = Functions.HasItem("BatteryPack")
        if not Tool and not BPack then return end
        if Tool and Tool:GetAttribute("LightSource") then
            if Tool:GetAttribute("Durability") and Tool:GetAttribute("DurabilityMax")
                and Tool:GetAttribute("Durability") > Tool:GetAttribute("DurabilityMax") then return end
        elseif not BPack then return end
        if BPack and BPack:GetAttribute("Durability") >= BPack:GetAttribute("DurabilityMax") then return end
    end

    if Prompt.Name == "HerbPrompt" then
        local Effects = Globals.MainUI.MainFrame.Healthbar:FindFirstChild("Effects")
        if Effects and Effects.HerbGreenEffect.Visible then return end
    end

    if (Prompt.Parent.Name == "LibraryHintPaper" or Prompt.Parent.Name == "PickupItem") and (Functions.HasItem("LibraryHintPaper") or Functions.HasItem("LibraryHintPaperHard")) then return end
    if Prompt.Parent.Name == "AlarmClock" and Functions.HasItem("AlarmClock") then return end
    if Prompt.Parent.Name == "KeyObtainFake" or Prompt.Parent.Name == "TithingPlate" then return end

    -- archives
    if Prompt.Parent.Name == "ArchivesStorageBox" then return end
    if Prompt.Parent.Name == "Briefcase" then return end
    if Prompt.Name == "SinkPrompt" or Prompt.Parent.Name == "Faucet" then return end
    if Prompt.Parent.Name == "PaperPlanePickup" or Prompt.Parent.Name == "PaperPlane" then return end
    if Prompt.Name == "ManualOpenPrompt" or Prompt.Name == "EntryPrompt" then return end
    if Prompt.Parent.Parent.Name == "ArchivesLargePrinter" then return end
    if Prompt.Name == "TrashcanPrompt" then return end
    if Prompt.Parent.Name == "Keyboard" then return end
    if Prompt.Name == "CartPrompt" or Prompt.Parent.Parent.Name == "ArchivesOfficeChair" then return end
    if Prompt.Parent.Name == "ArchivesTerminal" then return end
    if Prompt.Name == "VendorPrompt" then return end
    if Prompt.Parent.Name == "SeatPart" or Prompt.Name == "SeatPrompt" then return end

    Functions.FirePrompt(Prompt)
    TriggerDebounce = true
    if Floor == "OldHotel" then task.wait() end
    TriggerDebounce = false
end

Globals.LastAutoInteractFire = tick()
Connections.AutoInteract = Services.RunService.Heartbeat:Connect(function()
    local Active = Toggles.AutoInteractToggle.Value or Options.AutoInteractKeybind:GetState()
    if not Active then return end
    if tick() - Globals.LastAutoInteractFire < 1/60 then return end
    for _, Prompt in Objects.Prompts do
        if Prompt:GetAttribute("ParentRoom") and tonumber(Prompt:GetAttribute("ParentRoom")) ~= tonumber(LocalPlayer:GetAttribute("CurrentRoom")) then continue end
        if Prompt.Parent and (Prompt.Parent:IsA("BasePart") or Prompt.Parent:IsA("Model")) then
            local Distance
            if Prompt.Parent:IsA("BasePart") then
                Distance = LocalPlayer:DistanceFromCharacter(Prompt.Parent.Position)
            else
                Distance = LocalPlayer:DistanceFromCharacter(Prompt.Parent:GetPivot().Position)
            end
            if Distance <= Prompt.MaxActivationDistance and Prompt.Enabled
                or Distance <= Prompt.MaxActivationDistance and Prompt.Name == "LongPushPrompt"
                or Distance <= Prompt.MaxActivationDistance and Prompt.Name == "BigPropPrompt" then
                task.spawn(Functions.TriggerPrompt, Prompt)
            end
        end
    end
    Globals.LastAutoInteractFire = tick()
end)

-- ════════════════════════════════════════════════════════════════
-- INFINITE ITEMS HANDLER
-- ════════════════════════════════════════════════════════════════
Connections.InfiniteItemsHandler = Services.ProximityPromptService.PromptTriggered:Connect(function(Object)
    if not Object:GetAttribute("FakePrompt") then return end
    local ToolNames = { "Lockpick","Shears","SkeletonKey","Key","GeneratorFuse","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
    local AnimateToolNames = { "Lockpick","Shears","SkeletonKey","Key","KeyElectrical","KeyBackdoor","KeyIron", "Multitool" }
    local Tool
    for _, N in ToolNames do Tool = Character:FindFirstChild(N) if Tool then break end end
    local Prompt = Object
    local LockPromptNames = { UnlockPrompt=true, SkullPrompt=true, LockPrompt=true, ThingToEnable=true, FusesPrompt=true }
    local IsLockPrompt = LockPromptNames[Object.Name]
        or (Object.Parent and Object.Parent:GetAttribute("Locked") == true)
        or (Object.Parent and Object.Parent.Parent and Object.Parent.Parent.Name == "Locker_Small_Locked" and Object.Name == "ActivateEventPrompt")
    if IsLockPrompt then
        if Options.AutoInteractIgnoreList.Value["Locks"] then return end
        local KeyItems = { "Key","GeneratorFuse","KeyBackdoor","KeyElectrical","KeyIron","Lockpick","SkeletonKey","Shears","Multitool" }
        local OffhandKeyItems = { "Key","GeneratorFuse","KeyElectrical","KeyIron" }
        local HasKey = false
        for _, K in KeyItems do if Functions.HasItem(K, true) then HasKey = true break end end
        for _, K in OffhandKeyItems do if Functions.HasItem(K) then HasKey = true break end end
        if not HasKey then return end
    end
    if Prompt.Parent.Name == "CuttableVines" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true)
        or Prompt.Parent.Name == "Chest_Vine" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true)
        or Prompt.Parent.Name == "Cellar" and not Functions.HasItem("Shears", true) and not Functions.HasItem("Multitool", true) then return end
    if Prompt.Parent.Name == "SkullLock" and not Functions.HasItem("SkeletonKey", true) then return end
    if Prompt.Parent.Name == "Lock1" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true)
        or Prompt.Parent.Name == "Lock2" and not Functions.HasItem("Lockpick", true) and not Functions.HasItem("Multitool", true) then return end
    if Functions.HasItem("Shears", true) and IsLockPrompt and Prompt.Parent.Name ~= "CuttableVines" and Prompt.Parent.Name ~= "Chest_Vine" and Prompt.Parent.Name ~= "Cellar" then return end

    if Tool and table.find(AnimateToolNames, Tool.Name) and Globals.UseAnimation and Globals.UseAnimationBreak then
        Globals.UseAnimation:Stop() Globals.UseAnimationBreak:Stop() Globals.UseAnimationBreak:Play()
        if Tool.Name == "Shears" then Tool:WaitForChild("Handle"):WaitForChild("sound_promptend"):Play() end
    end

    local AnyTool = Character:FindFirstChildOfClass("Tool")
    local ToolData = AnyTool and ItemNames[AnyTool.Name]
    if AnyTool and ToolData and Toggles.InfiniteItemsToggle.Value and Options.InfiniteItemsList.Value[ToolData] then
        Drops.ChildAdded:Once(function(NewTool)
            local P = NewTool:FindFirstChild("ModulePrompt")
            local RealPrompt = FakePrompts[Object]
            Functions.FirePrompt(P) Functions.FirePrompt(RealPrompt)
        end)
        Character.ChildAdded:Once(function(NewTool)
            if NewTool.Name == "Shears" then NewTool:WaitForChild("Handle"):WaitForChild("sound_promptend"):Play() end
        end)
        RemotesFolder.DropItem:FireServer(AnyTool)
    else
        local RealPrompt = FakePrompts[Object]
        Functions.FirePrompt(RealPrompt)
    end
end)

-- ════════════════════════════════════════════════════════════════
-- FLOOR REPLICATED & FOG HANDLERS
-- ════════════════════════════════════════════════════════════════
Connections.FloorReplicatedHandler = FloorReplicated.DescendantAdded:Connect(function(Object)
    if Object.Name == "GlitchScreech" then
        Modules.GlitchScreech = Object
        if Toggles.RemoveScreech.Value then Object.Name = "GlitchScreech_Disabled" end
    end
    if Object.Name:find("Jumpscare") and Object:IsA("ModuleScript")
        and not Object.Name:find("Eyestalk") and not Object.Name:find("Groundskeeper") and not Object.Name:find("Monument") then
        Object:SetAttribute("OriginalName", Object.Name)
        if Toggles.DisableEntityJumpscares.Value then Object.Name = Object.Name .. "_Disabled" end
        table.insert(Objects.JumpscareModules, Object)
    end
end)

if FloorReplicated:FindFirstChild("DigitalTimer") then
    Connections.HasteTimerConnection = FloorReplicated.DigitalTimer:GetPropertyChangedSignal("Value"):Connect(function()
        if Toggles.NotifyHasteTime.Value then Functions.Caption(Functions.GetHasteTime(), true) end
    end)
end

Connections.FogHandler = Services.Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
    if Services.Lighting.FogEnd ~= 10000000 then Globals.OldFog = Services.Lighting.FogEnd end
    if Toggles.RemoveCameraFog.Value then Services.Lighting.FogEnd = 10000000 end
end)

Connections.FogHandler2 = Services.Lighting.DescendantAdded:Connect(function(Object)
    if not Object:IsA("Atmosphere") then return end
    Object:SetAttribute("Density_Old", Object.Density)
    if Toggles.RemoveCameraFog.Value then Object.Density = 0 end
    local AtmoConn2 = Object:GetPropertyChangedSignal("Density"):Connect(function()
        if Object.Density ~= 0 then Object:SetAttribute("Density_Old", Object.Density) end
        if Toggles.RemoveCameraFog.Value then Object.Density = 0 end
    end)
    Object.Destroying:Once(function() AtmoConn2:Disconnect() end)
    table.insert(Connections, AtmoConn2)
    table.insert(Globals.FogInstances, Object)
end)

-- ════════════════════════════════════════════════════════════════
-- ENTITY SPAWN HANDLER
-- ════════════════════════════════════════════════════════════════
local RusherAliases = {
    Rush=true, Bash=true, Scribbles=true, DronesStampede=true, Ambush=true, Eyes=true,
    Lookman=true, Blitz=true, ["A-60"]=true, ["A-120"]=true, AR0xMBUSH=true, ["RNIUSHCG=="]=true, ["Custom Entity"]=true
}

local function HandleEntitySpawn(Entity)
    if not Entity or typeof(Entity) ~= "Instance" then return end
    local Model = Entity
    if Entity:IsA("Humanoid") then Model = Entity.Parent end
    if not Model or not Model:IsA("Model") then return end
    local EntityData = Entities[Model.Name]
    if not EntityData then return end
    if Model:GetAttribute("RushHub_EntityHandled") then return end
    Model:SetAttribute("RushHub_EntityHandled", true)

    while not Model.PrimaryPart do
        for _, Child in Model:GetChildren() do
            if Child:IsA("BasePart") then Model.PrimaryPart = Child end
        end
        if not Model.PrimaryPart then task.wait() end
    end
    task.wait(0.1)

    if not Model.PrimaryPart or LocalPlayer:DistanceFromCharacter(Model.PrimaryPart.Position) >= 10000 then return end

    local Alias = EntityData.Alias
    local RealAlias = Alias
    if Options.EntityList.Value[Alias] and Toggles.NotifyEntities.Value then
        local NotifyTitle = EntityData.NotifyMessage.Title
        local NotifyBody  = EntityData.NotifyMessage.Body
        local NotifyImage = EntityIcons[Model.Name]
        if Model.Name == "RushMoving" and Model.PrimaryPart.Name ~= "RushNew" then
            NotifyTitle = NotifyTitle:gsub("Rush", Model.PrimaryPart.Name)
            NotifyImage = Model.PrimaryPart:WaitForChild("Attachment").ParticleEmitter.Texture
            Alias = Model.PrimaryPart.Name
        end
        Functions.Notify({ Title = NotifyTitle, Body = NotifyBody, Image = NotifyImage, Time = Toggles.NotifyKeepNotifications.Value and Model or nil })
        if Toggles.EntityChatToggle.Value then Functions.SendChat(Alias .. " " .. Options.EntityChatMessage.Value) end
    end

    if Model.Name ~= "GloombatSwarm" then
        if Toggles.EntityESPToggle.Value and Options.EntityESPOptions.Value[RealAlias] then
            if Model.Name == "MonumentEntity" then
                Functions.AddESP({ Object = Model.Top, Text = Alias, Color = Options.EntityESPColor.Value })
            else
                Functions.AddESP({ Object = Model, Text = Alias, Color = Options.EntityESPColor.Value })
            end
        end
        table.insert(Objects.Entities, Model)
    end

    if RusherAliases[EntityData.Alias] then
        Instance.new("Humanoid", Model).Name = "HighlightHumanoid"
        local Root = Model.PrimaryPart
        if Root then Root.Transparency = 0.999 Root.Material = Enum.Material.Plastic end
    end

    if Model.Name == "Lookman" then
        CurrentRooms.ChildAdded:Wait()
        task.wait(10)
        Model:Destroy()
    end
end

Connections.EntityHandler = Services.Workspace.ChildAdded:Connect(HandleEntitySpawn)
Connections.EntityDescendantHandler = Services.Workspace.DescendantAdded:Connect(function(Descendant)
    local EntityModel = Descendant:IsA("Humanoid") and Descendant.Parent or Descendant
    if EntityModel and EntityModel:IsA("Model") and Entities[EntityModel.Name] then
        task.defer(function() HandleEntitySpawn(Descendant) end)
    end
end)

-- ════════════════════════════════════════════════════════════════
-- CLEANER & PROMPT FIXER
-- ════════════════════════════════════════════════════════════════
local LastClean = tick()
Connections.Cleaner = Services.RunService.Heartbeat:Connect(function()
    if tick() - LastClean <= 0.5 then return end
    LastClean = tick()
    for ArrayName, Array in Objects do
        local I = #Array
        while I >= 1 do
            local Object = Array[I]
            if Object == nil or not Object:IsDescendantOf(Services.Workspace) then
                table.remove(Array, I)
                local Conn = ESPConnections[Object]
                if Conn then
                    Conn:Disconnect() ESPConnections[Object] = nil
                    local Pos = table.find(Connections, Conn)
                    if Pos then table.remove(Connections, Pos) end
                end
            end
            I -= 1
        end
    end
end)

local LastPromptFix = tick()
Connections.PromptFixer = Services.RunService.Heartbeat:Connect(function()
    if tick() - LastPromptFix <= 0.5 then return end
    LastPromptFix = tick()
    for _, Prompt in Objects.Prompts do
        if Prompt:HasTag("DisableWhenEnabledOnClient") then Prompt:RemoveTag("DisableWhenEnabledOnClient") end
    end
end)

-- ════════════════════════════════════════════════════════════════
-- CHARACTER ADDED
-- ════════════════════════════════════════════════════════════════
if LocalPlayer.Character then
    task.spawn(function() Functions.HandleCharacter(LocalPlayer.Character) end)
end

LocalPlayer.CharacterAdded:Connect(function(NewCharacter)
    if Connections.MainHandler then
        Connections.MainHandler:Disconnect()
        Connections.MainHandler = nil
    end
    task.wait(0.5)
    Functions.HandleCharacter(NewCharacter)
end)

-- ════════════════════════════════════════════════════════════════
-- UNLOAD
-- ════════════════════════════════════════════════════════════════
Library:OnUnload(function()
    StopTimeShower(true)
    for Key, Connection in Connections do
        if type(Key) == "string" then
            pcall(function() Connection:Disconnect() end)
        else
            pcall(function() Key:Disconnect() end)
            pcall(function() Connection:Disconnect() end)
        end
    end

    for _, Object in Objects.Entities do
        if Object.Name == "Snare" or Object.Name == "GiggleCeiling" then
            local Hitbox = Object:FindFirstChild("Hitbox")
            if Hitbox then Hitbox.CanTouch = true end
        end
        if Object.Name == "GloomPile" then
            for _, Part in Object:GetDescendants() do
                if Part:IsA("BasePart") then Part.CanTouch = true end
            end
        end
        if Object.Name == "FakeDoor" or Object.Name == "DoorFake" then
            local Hidden = Object:FindFirstChild("Hidden")
            if Hidden then Hidden.CanTouch = true end
            local Lock = Object:FindFirstChild("Lock")
            if Lock and Lock:FindFirstChild("UnlockPrompt") then Lock.UnlockPrompt.Enabled = true end
        end
        if Object.Name == "SideroomSpace" then
            local Coll = Object:FindFirstChild("Collision")
            if Coll then Coll.CanCollide = false Coll.CanTouch = true end
        end
    end

    for _, Object in Objects.SeekBridges do Object:Destroy() end

    for _, Fog in Globals.FogInstances do
        Fog.Density = Fog:GetAttribute("Density_Old")
    end
    Services.Lighting.FogEnd = Globals.OldFog

    local Vignette = Globals.MainUI:FindFirstChild("HideVignette") or Globals.MainUI.MainFrame:FindFirstChild("HideVignette")
    if Vignette then Vignette.Image = "rbxassetid://6100076320" end

    local ModuleRestores = {
        Screech = "Screech", Glitch = "Glitch", Shade = "Shade",
        SpiderJumpscare = "SpiderJumpscare", A90 = "A90", Dread = "Dread", Void = "Void"
    }
    for Key, OriginalName in ModuleRestores do
        if Modules[Key] then Modules[Key].Name = OriginalName end
    end

    FakeEvents.Screech:Destroy()
    FakeEvents.Screech_Real.Parent = RemotesFolder
    FakeEvents.Shade:Destroy()
    FakeEvents.Shade_Real.Parent = RemotesFolder
    if FakeEvents.A90_Real then FakeEvents.A90:Destroy() FakeEvents.A90_Real.Parent = RemotesFolder end
    if FakeEvents.Surge_Real then FakeEvents.Surge:Destroy() FakeEvents.Surge_Real.Parent = RemotesFolder end

    Globals.SeekNodesFolder:Destroy()
    Globals.RoomsNodesFolder:Destroy()
    Globals.ManipulateBody:Destroy()

    local OldAmbient = CurrentRooms:FindFirstChild(tostring(LocalPlayer:GetAttribute("CurrentRoom"))):GetAttribute("Ambient")
    Services.TweenService:Create(Services.Lighting, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), { Ambient = OldAmbient }):Play()

    for _, Prompt in Objects.Prompts do
        if FakePrompts[Prompt] then
            FakePrompts[Prompt].Parent = Prompt.Parent
            Prompt:Destroy()
        end
        if Prompt.Parent then
            Prompt.HoldDuration = Prompt:GetAttribute("HoldDuration_Old") or Prompt.HoldDuration
            Prompt.RequiresLineOfSight = Prompt:GetAttribute("RequiresLineOfSight_Old") or Prompt.RequiresLineOfSight
            Prompt.MaxActivationDistance = Prompt:GetAttribute("MaxActivationDistance_Old") or Prompt.MaxActivationDistance
        end
    end

    if Character then
        Character:SetAttribute("CanJump", OldJump)
        Character:SetAttribute("CanSlide", OldSlide)
    end

    for _, Object in Services.Workspace:GetDescendants() do
        task.spawn(function() Functions.RemoveESP(Object) end)
    end

    if Humanoid then
        Humanoid.WalkSpeed = Functions.GetCurrentSpeed()
        Humanoid.JumpPower = 5
        Humanoid.HipHeight = 2.367
    end

    if Collision and RootPart then
        local BaseY = 0.18
        Collision.Position = RootPart.Position + Vector3.new(0, BaseY, 0)
        CollisionPart.Position = RootPart.Position + Vector3.new(0, BaseY, 0)
        CollisionPartClone.Position = RootPart.Position + Vector3.new(0, BaseY, 0)
    end

    if Character and Character:FindFirstChild("LowerTorso") and Character.LowerTorso:FindFirstChild("Root") then
        Character.LowerTorso.Root.C1 = Globals.OriginalC1
    end
    if Collision and Collision:FindFirstChild("CollisionCrouch") and RootPart then
        Collision.CollisionCrouch.Position = RootPart.Position + Vector3.new(0, -0.982, 0)
    end

    if CollisionClone then CollisionClone:Destroy() end
    if CollisionPartClone then CollisionPartClone:Destroy() end
    RushHub.ESPLibrary:Unload()

    if Main_Game then
        Main_Game.fovtarget = 70
        Main_Game.spring.Speed = 8
        Main_Game.tooloffset = Vector3.zero
    end

    if Globals.OriginalGetMoveVector then
        local Controls = require(LocalPlayer.PlayerScripts.PlayerModule):GetControls()
        Controls.GetMoveVector = Globals.OriginalGetMoveVector
    end

    -- Destroy FPS/Ping stats
    if StatsGui then StatsGui:Destroy() end

    getgenv().RushHub = nil
    shared.RushHubLoaded = false
end)

-- ════════════════════════════════════════════════════════════════
-- FINAL INITIALIZATION
-- ════════════════════════════════════════════════════════════════
while not Globals.MainUI do task.wait() end
RushHub.Interface.ApplySettingsTab(Window)
Library:Notify({ Title = "ZRHUB", Description = "Doors loaded. Press " .. tostring(Options.MenuKeybind.Value) .. " to toggle the UI.", Time = 5 })

-- ════════════════════════════════════════════════════════════════
-- END OF ZRHUB
-- ════════════════════════════════════════════════════════════════