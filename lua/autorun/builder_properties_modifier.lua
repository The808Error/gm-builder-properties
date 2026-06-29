local modelPropertyBlocked = CreateConVar( "builder_properties_block_setmodel", 0, { FCVAR_ARCHIVE } )

local function createPrompt( title, submitCallback )
    local frame = vgui.Create( "DFrame" )

    frame:SetTitle( title )
    frame:SetSize( 250, 55 )
    frame:Center()
    frame:SetSizable( false )
    frame:MakePopup()

    local entry = vgui.Create( "DTextEntry", frame )
    entry:SetPlaceholderText( "Asset path...")
    entry:RequestFocus()

    entry:Dock( FILL )

    entry.OnEnter = function( _, txt )
        submitCallback( txt )
        frame:Remove()
    end
end

local BUILDER_PROPERTY = {
    MODEL = 1,
    MATERIAL = 2,
    COLOR = 3
}

properties.Add( "builder_set", {
    MenuLabel = "Set Properties",
    MenuIcon = "icon16/cog.png",

    Action = function() end,

    Order = 603,

    Filter = function( _, ent, ply )
        if hook.Run( "CanProperty", ply, "builder_set", ent ) == false or ent:IsPlayer() then
            return false
        end

        return true
    end,

    MenuOpen = function( self, menu, ent )
        local subMenu = menu:AddSubMenu()

        -- Model
        if ent:GetClass() == "prop_physics" and modelPropertyBlocked:GetInt() <= 0 then
            subMenu:AddOption( "Model", function()
                createPrompt( "Paste Model", function( mdl )
                    self:MsgStart()

                    net.WriteEntity( ent )
                    net.WriteUInt( BUILDER_PROPERTY.MODEL, 3 )
                    net.WriteTable{ mdl = mdl }

                    self:MsgEnd()
                end )
            end ):SetIcon( "icon16/shape_handles.png" )
        end

        -- Material
        subMenu:AddOption( "Material", function()
            createPrompt( "Paste Material", function( mat )
                self:MsgStart()

                net.WriteEntity( ent )
                net.WriteUInt( BUILDER_PROPERTY.MATERIAL, 3 )
                net.WriteTable{ mat = mat }

                self:MsgEnd()
            end )
        end ):SetIcon( "icon16/image.png" )

        -- Color
        subMenu:AddOption( "Color", function()
            if not IsValid( ent ) then return end
            
            local frame = vgui.Create( "DFrame" )
            frame:SetSize( 260, 290 )
            frame:Center()
            frame:SetSizable( false )
            frame:SetTitle( "Color Picker" )
            frame:MakePopup()

            local colorMixer = vgui.Create( "DColorMixer", frame )
            colorMixer:Dock( TOP )
            colorMixer:SetColor( ent:GetColor() )

            local confirmBtn = vgui.Create( "DButton", frame )
            confirmBtn:Dock( BOTTOM )
            confirmBtn:SetText( "Apply" )

            confirmBtn.DoClick = function()
                self:MsgStart()

                net.WriteEntity( ent )
                net.WriteUInt( BUILDER_PROPERTY.COLOR, 3 )
                net.WriteTable{ clr = colorMixer:GetColor() }

                self:MsgEnd()
            end


        end ):SetIcon( "icon16/paintbrush.png" )
    end,

    Receive = function( self, _, ply )
        local ent = net.ReadEntity()

        if not ent:IsValid() then return end
        if not properties.CanBeTargeted( ent, ply ) then return end
        if not self:Filter( ent, ply ) then return end

        local editType = net.ReadUInt( 3 )
        local newProperty = net.ReadTable()

        if editType == BUILDER_PROPERTY.MODEL and ent:GetClass() == "prop_physics" and modelPropertyBlocked:GetInt() <= 0 then
            local mdl = newProperty.mdl

            if hook.Run( "PlayerSpawnObject", ply, mdl ) == false or not util.IsValidModel( mdl ) then
                ply:PrintMessage( HUD_PRINTTALK, "Invalid or blacklisted model" )

                return
            end
            
            local motionEnabled = ent:GetPhysicsObject():IsMotionEnabled()

            ent:SetModel( mdl )
            ent:PhysicsInit( SOLID_VPHYSICS )
            ent:SetMoveType( MOVETYPE_VPHYSICS )
            ent:SetSolid( SOLID_VPHYSICS )

            local phys = ent:GetPhysicsObject()
            phys:Wake()
            phys:EnableMotion( motionEnabled )

        elseif editType == BUILDER_PROPERTY.MATERIAL then
            ent:SetMaterial( newProperty.mat )

        elseif editType == BUILDER_PROPERTY.COLOR then
            local clr = newProperty.clr
            local data = {
                Color = clr,
                RenderMode = ent:GetRenderMode()
            }
            
            if data.RenderMode == RENDERMODE_NORMAL and clr.a < 255 then
                data.RenderMode = RENDERMODE_TRANSCOLOR
            end

            ent:SetColor( clr )
            
            if data.RenderMode then
                ent:SetRenderMode( data.RenderMode )
            end

            -- Have to make sure it gets saved
            duplicator.StoreEntityModifier( ent, "colour", data )
        end
    end
} )
