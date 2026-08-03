properties.Add( "builder_copy", {
    MenuLabel = "Copy Properties",
    MenuIcon = "icon16/page_copy.png",

    Order = 602,
    PrependSpacer = true,

    Action = function() end,

    Filter = function( _, ent )
        return true
    end,

    MenuOpen = function( _, menu, ent )
        local subMenu = menu:AddSubMenu()

        ent = ent.AttachedEntity or ent -- Get effect entity if present

        local mdl = ent:GetModel()
        local mat = ent:GetMaterial()

        if not mat or mat == "" then
            mat = ent:GetMaterials()[1]
        end

        local clr = ent:GetColor()
        local class = ent:GetClass()


        -- Model
        subMenu:AddOption( "Model", function()
            SetClipboardText( mdl )

        end ):SetIcon( "icon16/shape_handles.png" )

        -- Material
        subMenu:AddOption( "Material", function()
            SetClipboardText( mat )

        end ):SetIcon( "icon16/image.png" )

        -- Color
        subMenu:AddOption( "Color", function()
            SetClipboardText( string.format( "%d, %d, %d, %d", clr.r, clr.g, clr.b, clr.a ) )

        end ):SetIcon( "icon16/paintbrush.png" )

        
        subMenu:AddSpacer()

        -- Class
        subMenu:AddOption( "Class", function()
            SetClipboardText( class )

        end ):SetIcon( "icon16/information.png" )
    end
} )
