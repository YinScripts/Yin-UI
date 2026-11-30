local function resetScrollTop(scrollingFrame)
    task.defer(function()
        if scrollingFrame and scrollingFrame.Parent then
            -- Arreglo (Nick: "al activar un toggle me manda al principio"): crear un elemento en una pestaña
            -- (un aviso al tocar un toggle, por ejemplo) la subía al principio. Si la pestaña está abierta, se deja donde está.
            if scrollingFrame:GetAttribute("YYTabPage") and scrollingFrame.Visible then return end
            scrollingFrame.CanvasPosition = Vector2.new(0, 0)
        end
    end)
end