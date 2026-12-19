-- Pestaña Comunidad: el host suministra transporte y conversión de ajustes.
return function(window, opts)
    assert(type(window) == "table" and type(window.CreateTab) == "function", "Falta ventana Yin-UI")
    opts = opts or {}
    assert(type(opts.request) == "function", "Falta transporte HTTP")
    assert(type(opts.apiUrl) == "string" and opts.apiUrl ~= "", "Falta URL de Comunidad")
    local player = game:GetService("Players").LocalPlayer
    local http = game:GetService("HttpService")
    local tab = window:CreateTab("Comu", "Community", "rbxassetid://82910060656954")
    local page = tab.Page
    local root = Instance.new("Frame")
    root.Name = "YinCommunity"
    root.Size = UDim2.new(1, -12, 0, 0)
    root.AutomaticSize = Enum.AutomaticSize.Y
    root.BackgroundTransparency = 1
    root.LayoutOrder = 1
    root.ZIndex = 9
    root.Parent = page
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = root
    local order = 0
    local themed={}
    local function style(obj,role)
        local found=false
        for _,entry in ipairs(themed) do if entry.obj==obj then entry.role=role;found=true;break end end
        if not found then themed[#themed+1]={obj=obj,role=role} end
        if type(opts.getTheme)~="function" then return end
        local ok,t=pcall(opts.getTheme);if not ok or type(t)~="table" then return end
        if role=="accent" then obj.BackgroundColor3=t.Accent;obj.TextColor3=t.AccentText or t.Text
        elseif role=="navactive" then obj.BackgroundColor3=t.TabActive or t.Accent;obj.TextColor3=t.Text
        elseif role=="nav" then obj.BackgroundColor3=t.Background;obj.TextColor3=t.Text
        elseif role=="marker" then obj.BackgroundColor3=t.Accent
        elseif role=="accentstroke" then obj.Color=t.Accent
        elseif role=="button" then obj.BackgroundColor3=t.Secondary;obj.TextColor3=t.Text
        elseif role=="input" then obj.BackgroundColor3=t.Secondary;obj.TextColor3=t.Text;obj.PlaceholderColor3=t.TextDim
        elseif role=="card" then obj.BackgroundColor3=t.Secondary
        elseif role=="stroke" then obj.Color=t.Stroke
        elseif role=="notice" then obj.BackgroundColor3=t.Secondary;obj.TextColor3=t.TextDim
        elseif role=="bar" then obj.BackgroundColor3=t.Background
        elseif role=="text" then obj.TextColor3=t.Text
        elseif role=="dim" then obj.TextColor3=t.TextDim end
    end
    local function refreshTheme()
        local old=themed;themed={}
        for _,entry in ipairs(old) do if entry.obj.Parent then style(entry.obj,entry.role) end end
    end
    local function add(class, properties, parent)
        local obj = Instance.new(class)
        local container = parent or root
        if obj:IsA("GuiObject") then obj.ZIndex = container.ZIndex + 1 end
        for k,v in pairs(properties) do obj[k] = v end
        obj.Parent = container
        return obj
    end
    local function nextOrder() order = order + 1; return order end
    local function label(text, height)
        local obj=add("TextLabel", {Size=UDim2.new(1,0,0,height or 25),BackgroundTransparency=1,
            Text=text,TextColor3=Color3.fromRGB(240,240,245),Font=Enum.Font.Gotham,
            TextSize=14,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=nextOrder()})
        style(obj,"text");return obj
    end
    local function button(text, parent)
        local b=add("TextButton", {Size=UDim2.new(1,0,0,58),BackgroundColor3=Color3.fromRGB(63,53,84),BackgroundTransparency=0.43,
            Text=text,TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,
            TextSize=14,AutoButtonColor=true,LayoutOrder=nextOrder()},parent)
        add("UICorner",{CornerRadius=UDim.new(0,11)},b)
        local line=add("UIStroke",{Thickness=1,Transparency=0.68},b);style(line,"stroke")
        style(b,"button")
        return b
    end
    local function textbox(hint, maxLength)
        local box=add("TextBox",{Size=UDim2.new(1,0,0,58),BackgroundColor3=Color3.fromRGB(38,38,47),BackgroundTransparency=0.43,
            Text="",PlaceholderText=hint,TextColor3=Color3.fromRGB(255,255,255),
            PlaceholderColor3=Color3.fromRGB(180,180,190),Font=Enum.Font.Gotham,
            TextSize=14,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=nextOrder()})
        add("UICorner",{CornerRadius=UDim.new(0,11)},box)
        add("UIPadding",{PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14)},box)
        local line=add("UIStroke",{Thickness=1,Transparency=0.68},box);style(line,"stroke")
        style(box,"input")
        box:GetPropertyChangedSignal("Text"):Connect(function()
            if #box.Text > maxLength then box.Text=string.sub(box.Text,1,maxLength) end
        end)
        return box
    end
    local toolbar=add("Frame",{Name="CommunityToolbar",Size=UDim2.new(1,0,0,44),BackgroundTransparency=1,LayoutOrder=1})
    local search=textbox("Buscar en publicaciones cargadas",80)
    search.Name="CommunitySearch";search.Parent=toolbar;search.Size=UDim2.new(1,-106,1,0);search.Position=UDim2.fromOffset(0,0)
    local status=label("Preparando comunidad...",20)
    status.Name="CommunityStatus";status.LayoutOrder=2;status.TextSize=12;style(status,"dim")
    local category="theme"
    local filter="all"
    local composing=false
    local selectCategory=button("Categoría: Temas")
    local name=textbox("Nombre de la publicación",60)
    local description=textbox("Descripción",240)
    local image=textbox("Imagen: ID de Roblox o enlace directo de GitHub",500)
    local statsGroupButton=button("Compartir ajustes: Todas las pestañas")
    statsGroupButton.Name="ConfigGroupSelector";statsGroupButton.Visible=false
    local statsGroupIndex,statsGroup=0,nil
    local modeButton=button("Toggle: solo diseño")
    local builtinButton=button("Función: seleccionar")
    local codeBox=textbox("Código para compartir (revisar antes de usar)",8000)
    codeBox.MultiLine=true;codeBox.TextWrapped=true;codeBox.Size=UDim2.new(1,0,0,140)
    codeBox.TextYAlignment=Enum.TextYAlignment.Top
    modeButton.Visible=false;builtinButton.Visible=false;codeBox.Visible=false
    local mode,selectedBuiltin,builtinIndex="visual",nil,0
    local codeViewer=textbox("Código de la publicación",8000)
    codeViewer.MultiLine=true;codeViewer.TextEditable=false;codeViewer.TextWrapped=true;codeViewer.TextYAlignment=Enum.TextYAlignment.Top;codeViewer.Size=UDim2.new(1,0,0,140);codeViewer.Visible=false
    local copyCode=button("Copiar código")
    copyCode.Visible=false
    local hideCode=button("Cerrar código")
    hideCode.Visible=false
    local publish=button("Publicar")
    local refresh=button("↻  Actualizar",toolbar)
    refresh.Name="CommunityRefresh";refresh.Size=UDim2.fromOffset(98,44);refresh.Position=UDim2.new(1,-98,0,0);refresh.TextSize=12
    local cards=add("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
        BackgroundTransparency=1,LayoutOrder=nextOrder()})
    add("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},cards)
    local loadMore=button("Cargar más")
    loadMore.Visible=false
    -- El feed ocupa la parte superior; el formulario se muestra únicamente desde +.
    cards.LayoutOrder=3;loadMore.LayoutOrder=4
    selectCategory.LayoutOrder=101;name.LayoutOrder=102;description.LayoutOrder=103;image.LayoutOrder=104
    statsGroupButton.LayoutOrder=105;modeButton.LayoutOrder=105;builtinButton.LayoutOrder=106;codeBox.LayoutOrder=107
    publish.LayoutOrder=108
    codeViewer.LayoutOrder=10;copyCode.LayoutOrder=11;hideCode.LayoutOrder=12
    local cancel=button("Volver al feed");cancel.LayoutOrder=109
    local function showComposer(value)
        composing=value
        selectCategory.Visible=value;name.Visible=value;description.Visible=value;image.Visible=value;publish.Visible=value;cancel.Visible=value
        statsGroupButton.Visible=value and category=="config"
        modeButton.Visible=value and category=="toggle"
        builtinButton.Visible=value and category=="toggle" and mode=="builtin"
        codeBox.Visible=value and category=="toggle" and mode=="code"
        cards.Visible=not value;toolbar.Visible=not value
        if value then loadMore.Visible=false end
    end
    showComposer(false)
    local busy=false
    local adminKey=nil
    local nextCursor=nil
    local function call(method,path,body,secret)
        local config={Url=opts.apiUrl..path,Method=method,Headers={["Content-Type"]="application/json",["X-Yin-User-Id"]=tostring(player.UserId)}}
        if body then config.Body=http:JSONEncode(body) end
        if secret then config.Headers.Authorization="Bearer "..secret end
        local response=opts.request(config)
        if type(response) ~= "table" then error("Respuesta no disponible") end
        local code=tonumber(response.StatusCode or response.Status or 0) or 0
        if code < 200 or code >= 300 then error("HTTP "..tostring(code)) end
        return http:JSONDecode(response.Body or "")
    end
    local searchableCards={}
    local function filterCards()
        local query=string.lower(search.Text or ""):match("^%s*(.-)%s*$")
        local visible=0
        for _,entry in ipairs(searchableCards) do
            local matches=query=="" or string.find(entry.text,query,1,true)~=nil
            entry.card.Visible=matches
            if matches then visible=visible+1 end
        end
        if query~="" then
            status.Text=tostring(visible).." resultados en publicaciones cargadas"
        else
            status.Text=#searchableCards==0 and "Todavía no hay publicaciones." or tostring(#searchableCards).." publicaciones cargadas"
        end
    end
    search:GetPropertyChangedSignal("Text"):Connect(filterCards)
    local function clearCards()
        searchableCards={}
        for _,child in ipairs(cards:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
    end
    copyCode.MouseButton1Click:Connect(function()
        if type(setclipboard)~="function" then status.Text="Tu ejecutor no permite copiar.";return end
        local ok=pcall(setclipboard,codeViewer.Text)
        status.Text=ok and "Código copiado. Revisalo antes de usarlo." or "No se pudo copiar."
    end)
    hideCode.MouseButton1Click:Connect(function() codeViewer.Text="";codeViewer.Visible=false;copyCode.Visible=false;hideCode.Visible=false end)
    statsGroupButton.MouseButton1Click:Connect(function()
        local groups=type(opts.configGroups)=="function" and opts.configGroups() or {}
        if type(groups)~="table" then groups={} end
        statsGroupIndex=(statsGroupIndex+1)%(#groups+1)
        statsGroup=statsGroupIndex==0 and nil or groups[statsGroupIndex]
        statsGroupButton.Text=statsGroup and ("Compartir ajustes: "..statsGroup) or "Compartir ajustes: Todas las pestañas"
    end)
    modeButton.MouseButton1Click:Connect(function()
        mode=mode=="visual" and "builtin" or (mode=="builtin" and "code" or "visual")
        modeButton.Text=mode=="visual" and "Toggle: solo diseño" or (mode=="builtin" and "Toggle: función existente" or "Toggle: código")
        builtinButton.Visible=mode=="builtin";codeBox.Visible=mode=="code"
    end)
    builtinButton.MouseButton1Click:Connect(function()
        if type(opts.listBuiltins)~="function" then status.Text="Funciones no disponibles.";return end
        local ok,list=pcall(opts.listBuiltins)
        if not ok or type(list)~="table" or #list==0 then status.Text="Todavía no hay funciones disponibles.";return end
        builtinIndex=builtinIndex % #list + 1
        selectedBuiltin=list[builtinIndex].id
        builtinButton.Text="Función: "..tostring(list[builtinIndex].name or selectedBuiltin)
    end)
    local function showPosts(append)
        if busy then return end
        if append and not nextCursor then return end
        local path=filter=="all" and "/posts" or "/posts?category="..filter
        if append then path=path..(filter=="all" and "?" or "&").."before="..nextCursor end
        if not append then nextCursor=nil;loadMore.Visible=false;clearCards() end
        busy=true
        status.Text="Cargando publicaciones..."
        task.spawn(function()
            local ok,res=pcall(call,"GET",path)
            if not root.Parent then return end
            if not ok or type(res) ~= "table" or type(res.posts) ~= "table" then
                status.Text="No se pudo cargar la comunidad."
                busy=false
                return
            end
            nextCursor=type(res.nextCursor)=="string" and res.nextCursor:match("^%d+$") and res.nextCursor or nil
            loadMore.Visible=nextCursor~=nil
            status.Text=#res.posts == 0 and "Todavía no hay publicaciones." or tostring(#res.posts).." publicaciones"
            for _,post in ipairs(res.posts) do
                local imageValue=tostring(post.image or ""):match("^%s*(.-)%s*$")
                local hasImage=imageValue~=""
                local card=add("Frame",{Name="CommunityPost",Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
                    BackgroundColor3=Color3.fromRGB(29,31,35),BackgroundTransparency=0,BorderSizePixel=0,LayoutOrder=nextOrder()},cards)
                add("UICorner",{CornerRadius=UDim.new(0,12)},card)
                local cardLine=add("UIStroke",{Thickness=1,Transparency=0.60},card);style(cardLine,"stroke")
                add("UIPadding",{PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14)},card)
                add("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},card)
                local authorId=tostring(post.authorId or "")
                local authorName=tostring(post.author or "Desconocido")
                local header=add("Frame",{Name="PostHeader",Size=UDim2.new(1,0,0,36),BackgroundTransparency=1,LayoutOrder=1},card)
                local avatar=add("ImageLabel",{Name="AuthorAvatar",Size=UDim2.fromOffset(36,36),Position=UDim2.fromOffset(0,0),
                    BackgroundTransparency=0.45,Image=authorId:match("^%d+$") and ("rbxthumb://type=AvatarHeadShot&id="..authorId.."&w=150&h=150") or ""},header)
                add("UICorner",{CornerRadius=UDim.new(1,0)},avatar);style(avatar,"card")
                local authorLabel=add("TextLabel",{Name="AuthorName",Size=UDim2.new(1,-46,1,0),Position=UDim2.fromOffset(46,0),
                    BackgroundTransparency=1,Text="@"..authorName,RichText=false,TextTruncate=Enum.TextTruncate.AtEnd,
                    TextColor3=Color3.fromRGB(240,240,245),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},header)

                local titleLabel=add("TextLabel",{Name="PostTitle",Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2,
                    BackgroundTransparency=1,Text=tostring(post.title or ""),RichText=false,TextWrapped=true,
                    TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},card)

                local detailLabel=add("TextLabel",{Name="PostDescription",Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=3,
                    BackgroundTransparency=1,Text=tostring(post.description or ""),Visible=tostring(post.description or "")~="",RichText=false,TextWrapped=true,
                    TextYAlignment=Enum.TextYAlignment.Top,TextColor3=Color3.fromRGB(235,235,239),
                    Font=Enum.Font.Gotham,TextSize=15,LineHeight=1.2,TextXAlignment=Enum.TextXAlignment.Left},card)

                if hasImage then
                    local thumb=add("ImageLabel",{Name="PostImage",Size=UDim2.new(1,0,0,170),LayoutOrder=4,
                        BackgroundColor3=Color3.fromRGB(55,53,65),BackgroundTransparency=0.35,Image="",ScaleType=Enum.ScaleType.Crop},card)
                    add("UICorner",{CornerRadius=UDim.new(0,9)},thumb);style(thumb,"card")
                    if imageValue:match("^%d+$") then thumb.Image="rbxassetid://"..imageValue
                    elseif type(opts.resolveImage)=="function" then
                        task.spawn(function()
                            local imageOk,resolved=pcall(opts.resolveImage,imageValue)
                            if imageOk and type(resolved)=="string" and thumb.Parent then thumb.Image=resolved end
                        end)
                    end
                end
                searchableCards[#searchableCards+1]={card=card,text=string.lower(tostring(post.title or "").." "..tostring(post.description or "").." "..authorName)}
                local isCode=post.category=="toggle" and type(post.data)=="table" and type(post.data.action)=="table" and post.data.action.type=="code"
                local canDelete=adminKey and type(post.id)=="string" and post.id:match("^[%da-fA-F%-]+$") and #post.id==36
                local actionRow=add("Frame",{Name="PostActions",Size=UDim2.new(1,0,0,40),BackgroundTransparency=1,LayoutOrder=5},card)
                local likeButton=add("TextButton",{Name="LikeButton",Size=UDim2.fromOffset(88,40),BackgroundTransparency=1,
                    Text="",AutoButtonColor=true},actionRow)
                local heart=add("ImageLabel",{Name="LikeHeart",Size=UDim2.fromOffset(22,22),Position=UDim2.fromOffset(2,9),
                    BackgroundTransparency=1,Image="rbxassetid://116559368303288"},likeButton)
                local countLabel=add("TextLabel",{Name="LikeCount",Size=UDim2.new(1,-31,1,0),Position=UDim2.fromOffset(31,0),
                    BackgroundTransparency=1,Text="0",TextColor3=Color3.fromRGB(225,225,225),Font=Enum.Font.GothamBold,
                    TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},likeButton)
                local liked=post.liked==true
                local count=math.max(0,tonumber(post.likes) or 0)
                local function paintLike()
                    countLabel.Text=tostring(count)
                    heart.ImageColor3=liked and Color3.fromRGB(255,78,133) or Color3.fromRGB(200,200,200)
                    heart.ImageTransparency=liked and 0 or 0.35
                end
                paintLike()
                local likeBusy=false
                likeButton.MouseButton1Click:Connect(function()
                    if likeBusy or type(post.id)~="string" or not post.id:match("^[%da-fA-F%-]+$") or #post.id~=36 then return end
                    likeBusy=true
                    task.spawn(function()
                        local ok,result=pcall(call,"PUT","/posts/"..post.id.."/like",{userId=tostring(player.UserId),liked=not liked})
                        likeBusy=false
                        if not card.Parent then return end
                        if ok and type(result)=="table" and type(result.liked)=="boolean" and type(result.likes)=="number" then
                            liked=result.liked;count=math.max(0,result.likes);paintLike()
                        else status.Text="No se pudo actualizar el like. Intentá de nuevo." end
                    end)
                end)
                if post.category~="other" then
                    local apply=button(isCode and "Ver código" or "Aplicar",actionRow)
                    apply.Name="PostApply";apply.Size=UDim2.fromOffset(112,38);apply.Position=UDim2.new(1,canDelete and -230 or -112,0,1)
                    apply.BackgroundTransparency=0.14;apply.TextSize=13;style(apply,"accent")
                    apply.MouseButton1Click:Connect(function()
                        if isCode then
                            if type(opts.inspectToggle)~="function" then status.Text="Código no disponible.";return end
                            local okInspect,safe=pcall(opts.inspectToggle,post.data)
                            if not okInspect or not safe or not safe.action or type(safe.action.code)~="string" then status.Text="Código inválido.";return end
                            codeViewer.Text=safe.action.code;codeViewer.Visible=true;copyCode.Visible=true;hideCode.Visible=true
                            status.Text="Revisá el código antes de usarlo. El autor no está verificado."
                            return
                        end
                        if type(opts.apply)~="function" then status.Text="Aplicar todavía no está disponible.";return end
                        local okApply,result,reason=pcall(opts.apply,post.category,post.data,post.title)
                        status.Text=okApply and result~=false and (type(reason)=="string" and reason or "Aplicado.") or (okApply and type(reason)=="string" and reason or "No se pudo aplicar.")
                    end)
                end
                if canDelete then
                    local remove=button("Eliminar",actionRow)
                    remove.Size=UDim2.fromOffset(112,38)
                    remove.Position=UDim2.new(1,-112,0,1)
                    local confirmDelete=false
                    remove.MouseButton1Click:Connect(function()
                        if busy or not adminKey then return end
                        if not confirmDelete then
                            confirmDelete=true
                            remove.Text="¿Eliminar?"
                            status.Text="Tocá otra vez para eliminar esta publicación."
                            return
                        end
                        busy=true
                        status.Text="Eliminando publicación..."
                        local secret=adminKey
                        task.spawn(function()
                            local okDelete,result=pcall(call,"DELETE","/posts/"..post.id,nil,secret)
                            if not root.Parent then return end
                            busy=false
                            if okDelete and type(result)=="table" and result.deleted==true then
                                if card.Parent then card:Destroy() end
                                status.Text="Publicación eliminada."
                                showPosts()
                            else
                                status.Text="No se pudo eliminar. Revisá la clave."
                            end
                        end)
                    end)
                end
            end
            filterCards()
            busy=false
        end)
    end
    loadMore.MouseButton1Click:Connect(function() showPosts(true) end)
    local resetNavSelection
    -- Barra fija en el contenedor de la página, visible solo en esta pestaña.
    local nav=Instance.new("Frame")
    nav.Name="YinCommunityNavigation";nav.Size=UDim2.new(1,0,0,52);nav.Position=UDim2.new(0,0,1,-52)
    nav.BackgroundColor3=Color3.fromRGB(22,20,30);nav.BorderSizePixel=0;nav.ZIndex=30;nav.Parent=page.Parent
    nav.BackgroundTransparency=1
    style(nav,"bar")
    local function syncNav()nav.Visible=page.Visible end
    page:GetPropertyChangedSignal("Visible"):Connect(syncNav);syncNav()
    page.Size=UDim2.new(1,0,1,-58)
    local categories={{"Temas","theme"},{"Ajustes","config"},{"+","compose"},{"Toggles","toggle"},{"Otros","other"}}
    local navButtons={}
    for i,item in ipairs(categories) do
        local b=Instance.new("TextButton");b.Name="CommunityNav"..i;b.Size=UDim2.new(.2,-2,1,-8);b.Position=UDim2.new((i-1)*.2,1,0,4)
        b.BackgroundColor3=item[2]=="compose" and Color3.fromRGB(158,72,210) or Color3.fromRGB(38,35,48)
        b.Text=item[1];b.TextColor3=Color3.fromRGB(255,255,255);b.Font=Enum.Font.GothamBold;b.TextSize=item[2]=="compose" and 26 or 12;b.ZIndex=31;b.Parent=nav
        style(b,"nav")
        b.BackgroundTransparency=1
        b.AutoButtonColor=false
        local marker=Instance.new("Frame");marker.Name="ActiveMarker";marker.Size=UDim2.new(0,3,0.55,0);marker.Position=UDim2.new(0,3,0.225,0)
        marker.BorderSizePixel=0;marker.Visible=false;marker.ZIndex=32;marker.Parent=b
        style(marker,"marker")
        local markerCorner=Instance.new("UICorner");markerCorner.CornerRadius=UDim.new(1,0);markerCorner.Parent=marker
        local glow=Instance.new("UIStroke");glow.Thickness=2;glow.Transparency=0.55;glow.Parent=marker;style(glow,"accentstroke")
        local outline=Instance.new("UIStroke");outline.Name="YYActiveStroke";outline.Thickness=1;outline.Transparency=0.45
        outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;outline.Enabled=false;outline.Parent=b;style(outline,"accentstroke")
        local outlineFade=Instance.new("UIGradient");outlineFade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.85)});outlineFade.Parent=outline
        local fade=Instance.new("UIGradient");fade.Name="YYActiveGrad";fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.7,0.25),NumberSequenceKeypoint.new(1,0.6)});fade.Enabled=false;fade.Parent=b
        navButtons[#navButtons+1]={button=b,category=item[2],marker=marker,outline=outline,fade=fade}
        local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,10);c.Parent=b
        if item[2]~="compose" and type(opts.bindNavIcon)=="function" then
            local icon=Instance.new("ImageLabel");icon.Name="CommunityIcon";icon.Size=UDim2.fromOffset(20,20);icon.Position=UDim2.new(.5,-10,0,2)
            icon.BackgroundTransparency=1;icon.ZIndex=32;icon.Parent=b
            b.TextSize=10;b.TextYAlignment=Enum.TextYAlignment.Bottom
            local names={theme={"Themes","Temas"},config={"Settings","Ajustes"},toggle={"Effects","Efectos"},other={"Fan Art","Fan Art"}}
            local pair=names[item[2]];opts.bindNavIcon(icon,pair[1],pair[2])
        end
        b.MouseButton1Click:Connect(function()
            if busy then return end
            if item[2]~="compose" then filter=filter==item[2] and "all" or item[2] end
            for _,entry in ipairs(navButtons) do
                local selected=entry.category==item[2] and (item[2]=="compose" or filter==item[2])
                style(entry.button,selected and "navactive" or "nav")
                entry.button.BackgroundTransparency=selected and 0 or 1
                entry.marker.Visible=selected;entry.outline.Enabled=selected;entry.fade.Enabled=selected
                local ok,t=pcall(opts.getTheme or function()return nil end)
                if ok and t and t.Accent then entry.marker.BackgroundColor3=t.Accent end
            end
            if item[2]=="compose" then showComposer(true) else showComposer(false);showPosts() end
        end)
    end
    resetNavSelection=function()
        filter="all"
        for _,entry in ipairs(navButtons) do
            style(entry.button,"nav");entry.button.BackgroundTransparency=1
            entry.marker.Visible=false;entry.outline.Enabled=false;entry.fade.Enabled=false
        end
    end
    cancel.MouseButton1Click:Connect(function() resetNavSelection();showComposer(false);showPosts() end)
    if type(opts.bindThemeRefresh)=="function" then opts.bindThemeRefresh(refreshTheme) end
    -- Administración programática para herramientas del propietario, sin botón público en el feed.
    function tab:SetCommunityAdminKey(value)
        adminKey=type(value)=="string" and value~="" and value or nil
        showPosts()
    end
    selectCategory.MouseButton1Click:Connect(function()
        if busy then return end
        category=category=="theme" and "config" or (category=="config" and "toggle" or (category=="toggle" and "other" or "theme"))
        selectCategory.Text=category=="theme" and "Categoría: Temas" or (category=="config" and "Categoría: Configuraciones" or (category=="toggle" and "Categoría: Toggles" or "Categoría: Otros"))
        statsGroupButton.Visible=category=="config"
        modeButton.Visible=category=="toggle";builtinButton.Visible=category=="toggle" and mode=="builtin";codeBox.Visible=category=="toggle" and mode=="code"
        codeViewer.Text="";codeViewer.Visible=false;copyCode.Visible=false;hideCode.Visible=false
    end)
    refresh.MouseButton1Click:Connect(function() showPosts() end)
    publish.MouseButton1Click:Connect(function()
        if busy then return end
        if type(opts.capture) ~= "function" then status.Text="Publicar todavía no está disponible."; return end
        if name.Text:match("^%s*$") then status.Text="Escribí un nombre."; return end
        local action=mode=="visual" and {type="visual"} or (mode=="builtin" and {type="builtin",id=selectedBuiltin} or {type="code",code=codeBox.Text})
        if category=="config" then action={stats=true,group=statsGroup} end
        local ok,data,reason=pcall(opts.capture,category,action)
        if not ok or type(data) ~= "table" then status.Text=ok and type(reason)=="string" and reason or "No se pudieron leer los ajustes."; return end
        local encodedOk,encoded=pcall(function() return http:JSONEncode(data) end)
        if not encodedOk or #encoded>15000 then status.Text="La selección es demasiado grande para publicar.";return end
        local body={title=name.Text,description=description.Text,author=player.Name,authorId=tostring(player.UserId),
            category=category,image=image.Text,data=data}
        busy=true
        status.Text="Publicando..."
        task.spawn(function()
            local success=pcall(call,"POST","/posts",body)
            if not root.Parent then return end
            busy=false
            status.Text=success and "Publicado." or "No se pudo publicar. Revisá los datos."
            if success then filter=category;showComposer(false);showPosts() end
        end)
    end)
    showPosts()
    return tab
end
