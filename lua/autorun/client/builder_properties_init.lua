properties.Add( "builder_copy", {
    MenuLabel = "Copy Properties",
    MenuIcon = "icon16/page_copy.png",

    Order = 602,
    PrependSpacer = true,

    Action = function() end,

    Filter = function( _, ent )
        return not ( ent:IsPlayer() or ent:IsNPC() )
    end,

    MenuOpen = function( _, menu, ent )
        local subMenu = menu:AddSubMenu()

        -- Model
        subMenu:AddOption( "Model", function()
            SetClipboardText( ent:GetModel() )

        end ):SetIcon( "icon16/shape_handles.png" )

        -- Material
        subMenu:AddOption( "Material", function()
            local mat = ent:GetMaterial()

            if #mat == 0 then
                mat = ent:GetMaterials()[1]
            end

            SetClipboardText( mat )

        end ):SetIcon( "icon16/image.png" )

        -- Color
        subMenu:AddOption( "Color", function()
            local clr = ent:GetColor()

            SetClipboardText( string.format( "%d, %d, %d, %d", clr.r, clr.g, clr.b, clr.a ) )

        end ):SetIcon( "icon16/paintbrush.png" )

        
        subMenu:AddSpacer()

        -- Class
        subMenu:AddOption( "Class", function()
            SetClipboardText( ent:GetClass() )

        end ):SetIcon( "icon16/information.png" )
    end
} )
