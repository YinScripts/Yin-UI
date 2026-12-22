-- Comunidad puede desactivarse pasando Comunidad=false a CreateWindow.
if options.Comunidad ~= false then
    local okCommunity, communityError = pcall(function()
        local makeCommunityTab = (function()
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
    -- 20/12: textos en español e inglés (TextSpanish/TextEnglish: la libreria los cambia sola al cambiar de idioma)
    local function T(es, en) return GetText(es, en or es) end
    local function tr(obj, es, en)
        obj:SetAttribute("TextSpanish", es); obj:SetAttribute("TextEnglish", en or es); obj.Text = T(es, en)
    end
    local function label(es, en, height)
        local obj=add("TextLabel", {Size=UDim2.new(1,0,0,height or 25),BackgroundTransparency=1,
            Text=T(es,en),TextColor3=Color3.fromRGB(240,240,245),Font=Enum.Font.Gotham,
            TextSize=14,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=nextOrder()})
        obj:SetAttribute("TextSpanish", es); obj:SetAttribute("TextEnglish", en or es)
        style(obj,"text");return obj
    end
    local function button(es, en, parent)
        local b=add("TextButton", {Size=UDim2.new(1,0,0,58),BackgroundColor3=Color3.fromRGB(63,53,84),BackgroundTransparency=0.43,
            Text=T(es,en),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,
            TextSize=14,AutoButtonColor=true,LayoutOrder=nextOrder()},parent)
        b:SetAttribute("TextSpanish", es); b:SetAttribute("TextEnglish", en or es)
        add("UICorner",{CornerRadius=UDim.new(0,11)},b)
        local line=add("UIStroke",{Thickness=1,Transparency=0.68},b);style(line,"stroke")
        style(b,"button")
        return b
    end
    local function textbox(es, en, maxLength)
        local box=add("TextBox",{Size=UDim2.new(1,0,0,58),BackgroundColor3=Color3.fromRGB(38,38,47),BackgroundTransparency=0.43,
            Text="",PlaceholderText=T(es,en),TextColor3=Color3.fromRGB(255,255,255),
            PlaceholderColor3=Color3.fromRGB(180,180,190),Font=Enum.Font.Gotham,
            TextSize=14,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=nextOrder()})
        box:SetAttribute("PlaceholderSpanish", es); box:SetAttribute("PlaceholderEnglish", en or es)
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
    local search=textbox("Buscar en publicaciones cargadas","Search loaded posts",80)
    search.Name="CommunitySearch";search.Parent=toolbar;search.Size=UDim2.new(1,-212,1,0);search.Position=UDim2.fromOffset(0,0)
    local status=label("Preparando comunidad...","Loading community...",20)
    status.Name="CommunityStatus";status.LayoutOrder=2;status.TextSize=12;style(status,"dim")
    local function say(es, en) tr(status, es, en) end
    local category="theme"
    local filter="all"
    local composing=false
    -- 20/12: las 4 categorias a la vista (antes un boton que iba rotando)
    local selectCategory=add("Frame",{Name="CategoryPicker",Size=UDim2.new(1,0,0,44),BackgroundTransparency=1,LayoutOrder=nextOrder()})
    local categoryChips={}
    for i,item in ipairs({{"theme","Temas","Themes"},{"config","Ajustes","Settings"},{"toggle","Toggles","Toggles"},{"logo","Logo","Logo"},{"other","Otros","Other"}}) do
        local chip=button(item[2],item[3],selectCategory)
        chip.Name="Category_"..item[1];chip.Size=UDim2.new(.2,-4,1,0);chip.Position=UDim2.new((i-1)*.2,2,0,0);chip.TextSize=12
        categoryChips[#categoryChips+1]={button=chip,id=item[1]}
    end
    local name=textbox("Nombre de la publicación","Post name",60)
    local description=textbox("Descripción","Description",240)
    local image=textbox("Imagen: ID de Roblox o enlace directo de GitHub","Image: Roblox ID or direct GitHub link",500)
    local statsGroupButton=button("Compartir ajustes: Todas las pestañas","Share settings: All tabs")
    statsGroupButton.Name="ConfigGroupSelector";statsGroupButton.Visible=false
    local statsGroupIndex,statsGroup=0,nil
    local modeButton=button("Toggle: solo diseño","Toggle: design only")
    local builtinButton=button("Función: seleccionar","Function: select")
    -- 20/12: compartir tus logos flotantes propios (Estudio de logos). Se publican en "Otros" con data.kind = "logo"
    local logoButton=button("Logo: elegir uno tuyo","Logo: pick one of yours")
    logoButton.Visible=false
    local selectedLogo,logoIndex=nil,0
    local codeBox=textbox("Código para compartir (revisar antes de usar)","Code to share (review before using)",8000)
    codeBox.MultiLine=true;codeBox.TextWrapped=true;codeBox.Size=UDim2.new(1,0,0,140)
    codeBox.TextYAlignment=Enum.TextYAlignment.Top
    modeButton.Visible=false;builtinButton.Visible=false;codeBox.Visible=false
    local mode,selectedBuiltin,builtinIndex="visual",nil,0
    local codeViewer=textbox("Código de la publicación","Post code",8000)
    codeViewer.MultiLine=true;codeViewer.TextEditable=false;codeViewer.TextWrapped=true;codeViewer.TextYAlignment=Enum.TextYAlignment.Top;codeViewer.Size=UDim2.new(1,0,0,140);codeViewer.Visible=false
    local copyCode=button("Copiar código","Copy code")
    copyCode.Visible=false
    local hideCode=button("Cerrar código","Close code")
    hideCode.Visible=false
    local publish=button("Publicar","Publish")
    local refresh=button("↻  Actualizar","↻  Refresh",toolbar)
    refresh.Name="CommunityRefresh";refresh.Size=UDim2.fromOffset(98,44);refresh.Position=UDim2.new(1,-98,0,0);refresh.TextSize=12
    -- 20/12: orden del feed (sobre lo cargado): nuevos / mas gustados / mias
    local sortMode="new"
    local sortButton=button("Nuevos","Newest",toolbar)
    sortButton.Name="CommunitySort";sortButton.Size=UDim2.fromOffset(100,44);sortButton.Position=UDim2.new(1,-204,0,0);sortButton.TextSize=12
    local cards=add("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
        BackgroundTransparency=1,LayoutOrder=nextOrder()})
    add("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},cards)
    local loadMore=button("Cargar más","Load more")
    loadMore.Visible=false
    -- El feed ocupa la parte superior; el formulario se muestra únicamente desde +.
    cards.LayoutOrder=3;loadMore.LayoutOrder=4
    selectCategory.LayoutOrder=101;name.LayoutOrder=102;description.LayoutOrder=103;image.LayoutOrder=104
    statsGroupButton.LayoutOrder=105;modeButton.LayoutOrder=105;builtinButton.LayoutOrder=106;logoButton.LayoutOrder=106;codeBox.LayoutOrder=107
    publish.LayoutOrder=108
    codeViewer.LayoutOrder=10;copyCode.LayoutOrder=11;hideCode.LayoutOrder=12
    local cancel=button("Volver al feed","Back to feed");cancel.LayoutOrder=109
    local function showComposer(value)
        composing=value
        selectCategory.Visible=value;name.Visible=value;description.Visible=value;image.Visible=value;publish.Visible=value;cancel.Visible=value
        statsGroupButton.Visible=value and category=="config"
        modeButton.Visible=value and category=="toggle"
        builtinButton.Visible=value and category=="toggle" and mode=="builtin"
        logoButton.Visible=value and category=="logo"
        codeBox.Visible=value and category=="toggle" and mode=="code"
        cards.Visible=not value;toolbar.Visible=not value
        if value then loadMore.Visible=false end
    end
    showComposer(false)
    local busy=false
    local adminKey=nil
    local nextCursor=nil
    local function call(method,path,body,secret,ownerToken)
        local config={Url=opts.apiUrl..path,Method=method,Headers={["Content-Type"]="application/json",["X-Yin-User-Id"]=tostring(player.UserId)}}
        if body then config.Body=http:JSONEncode(body) end
        if secret then config.Headers.Authorization="Bearer "..secret end
        if ownerToken then config.Headers["X-Yin-Owner-Token"]=ownerToken end
        local response=opts.request(config)
        if type(response) ~= "table" then error("Respuesta no disponible") end
        local code=tonumber(response.StatusCode or response.Status or 0) or 0
        if code < 200 or code >= 300 then error("HTTP "..tostring(code)) end
        return http:JSONDecode(response.Body or "")
    end
    local searchableCards={}
    -- 20/12: tokens de dueño (el servidor los da una sola vez al publicar): permiten borrar tus propias publicaciones
    local OWNER_FILE="yyc/comu_owner.json"
    local ownerTokens={}
    pcall(function()
        if type(isfile)=="function" and isfile(OWNER_FILE) then
            local d=http:JSONDecode(readfile(OWNER_FILE))
            if type(d)=="table" then ownerTokens=d end
        end
    end)
    local function saveTokens()
        pcall(function()
            if type(writefile)~="function" then return end
            if type(makefolder)=="function" and type(isfolder)=="function" and not isfolder("yyc") then makefolder("yyc") end
            writefile(OWNER_FILE,http:JSONEncode(ownerTokens))
        end)
    end
    local function filterCards()
        local query=string.lower(search.Text or ""):match("^%s*(.-)%s*$")
        local visible=0
        for _,entry in ipairs(searchableCards) do
            local matches=(query=="" or string.find(entry.text,query,1,true)~=nil) and (sortMode~="mine" or entry.mine)
            entry.card.Visible=matches
            if matches then visible=visible+1 end
            entry.card.LayoutOrder=entry.idx
        end
        if query~="" then
            say(tostring(visible).." resultados en publicaciones cargadas",tostring(visible).." results in loaded posts")
        else
            if #searchableCards==0 then say("Todavía no hay publicaciones.","No posts yet.") else say(tostring(#searchableCards).." publicaciones cargadas",tostring(#searchableCards).." posts loaded") end
        end
    end
    -- busqueda: filtra al instante lo cargado y, si dejás de escribir 0.7 s, busca en TODAS las publicaciones (servidor)
    local searchSeq=0
    local showPosts
    search:GetPropertyChangedSignal("Text"):Connect(function()
        filterCards()
        searchSeq=searchSeq+1
        local mySeq=searchSeq
        task.delay(0.7,function() if mySeq==searchSeq and showPosts then showPosts() end end)
    end)
    sortButton.MouseButton1Click:Connect(function()
        sortMode=sortMode=="new" and "likes" or (sortMode=="likes" and "applies" or (sortMode=="applies" and "mine" or "new"))
        if sortMode=="new" then tr(sortButton,"Nuevos","Newest") elseif sortMode=="likes" then tr(sortButton,"Más ♥","Most ♥")
        elseif sortMode=="applies" then tr(sortButton,"Más usados","Most used") else tr(sortButton,"Mías","Mine") end
        if showPosts then showPosts() end
    end)
    -- 20/12: fecha de la publicacion ("hace 2 h"); createdAt puede venir en ms, en s o como texto ISO
    local function ago(v)
        local t=tonumber(v)
        if not t and type(v)=="string" then
            local ok,dt=pcall(function() return DateTime.fromIsoDate(v) end)
            if ok and dt then t=dt.UnixTimestamp end
        end
        if not t then return nil end
        if t>1e12 then t=t/1000 end
        local d=math.max(0,os.time()-t)
        if d<60 then return "hace un momento","just now" end
        if d<3600 then local m=math.floor(d/60) return "hace "..m.." min",m.." min ago" end
        if d<86400 then local h=math.floor(d/3600) return "hace "..h.." h",h.." h ago" end
        local dd=math.floor(d/86400)
        if dd<30 then return "hace "..dd.." d",dd.." d ago" end
        local mo=math.floor(dd/30) return "hace "..mo.." mes"..(mo>1 and "es" or ""),mo.." mo ago"
    end
    local function clearCards()
        searchableCards={}
        for _,child in ipairs(cards:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
    end
    copyCode.MouseButton1Click:Connect(function()
        if type(setclipboard)~="function" then say("Tu ejecutor no permite copiar.","Your executor can't copy.");return end
        local ok=pcall(setclipboard,codeViewer.Text)
        if ok then say("Código copiado. Revisalo antes de usarlo.","Code copied. Review it before using it.") else say("No se pudo copiar.","Couldn't copy.") end
    end)
    hideCode.MouseButton1Click:Connect(function() codeViewer.Text="";codeViewer.Visible=false;copyCode.Visible=false;hideCode.Visible=false end)
    statsGroupButton.MouseButton1Click:Connect(function()
        local groups=type(opts.configGroups)=="function" and opts.configGroups() or {}
        if type(groups)~="table" then groups={} end
        statsGroupIndex=(statsGroupIndex+1)%(#groups+1)
        statsGroup=statsGroupIndex==0 and nil or groups[statsGroupIndex]
        if statsGroup then tr(statsGroupButton,"Compartir ajustes: "..statsGroup,"Share settings: "..statsGroup) else tr(statsGroupButton,"Compartir ajustes: Todas las pestañas","Share settings: All tabs") end
    end)
    modeButton.MouseButton1Click:Connect(function()
        mode=mode=="visual" and "builtin" or (mode=="builtin" and "code" or "visual")
        if mode=="visual" then tr(modeButton,"Toggle: solo diseño","Toggle: design only") elseif mode=="builtin" then tr(modeButton,"Toggle: función existente","Toggle: existing function") else tr(modeButton,"Toggle: código","Toggle: code") end
        builtinButton.Visible=mode=="builtin";codeBox.Visible=mode=="code"
    end)
    builtinButton.MouseButton1Click:Connect(function()
        if type(opts.listBuiltins)~="function" then say("Funciones no disponibles.","Functions not available.");return end
        local ok,list=pcall(opts.listBuiltins)
        if not ok or type(list)~="table" or #list==0 then say("Todavía no hay funciones disponibles.","No functions available yet.");return end
        builtinIndex=builtinIndex % #list + 1
        selectedBuiltin=list[builtinIndex].id
        tr(builtinButton,"Función: "..tostring(list[builtinIndex].name or selectedBuiltin),"Function: "..tostring(list[builtinIndex].name or selectedBuiltin))
    end)
    function showPosts(append)
        if busy then return end
        if append and not nextCursor then return end
        local params={}
        if filter~="all" then params[#params+1]="category="..filter end
        if sortMode=="likes" or sortMode=="applies" then params[#params+1]="sort="..sortMode end
        local q=(search.Text or ""):match("^%s*(.-)%s*$")
        if q~="" then params[#params+1]="q="..http:UrlEncode(q) end
        if append then params[#params+1]="before="..nextCursor end
        local path="/posts"..(#params>0 and ("?"..table.concat(params,"&")) or "")
        if not append then nextCursor=nil;loadMore.Visible=false;clearCards() end
        busy=true
        say("Cargando publicaciones...","Loading posts...")
        task.spawn(function()
            local ok,res=pcall(call,"GET",path)
            if not root.Parent then return end
            if not ok or type(res) ~= "table" or type(res.posts) ~= "table" then
                say("No se pudo cargar la comunidad.","Couldn't load the community.")
                busy=false
                return
            end
            nextCursor=type(res.nextCursor)=="string" and res.nextCursor:match("^%d+$") and res.nextCursor or nil
            loadMore.Visible=nextCursor~=nil
            if #res.posts == 0 then say("Todavía no hay publicaciones.","No posts yet.") else say(tostring(#res.posts).." publicaciones",tostring(#res.posts).." posts") end
            for _,post in ipairs(res.posts) do
                local imageValue=tostring(post.image or ""):match("^%s*(.-)%s*$")
                local hasImage=imageValue~=""
                local card=add("Frame",{Name="CommunityPost",Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
                    BackgroundColor3=Color3.fromRGB(29,31,35),BackgroundTransparency=0,BorderSizePixel=0,LayoutOrder=nextOrder()},cards)
                card:SetAttribute("ThemeRole","Secondary");style(card,"card")
                add("UICorner",{CornerRadius=UDim.new(0,12)},card)
                local cardLine=add("UIStroke",{Thickness=1,Transparency=0.60},card);style(cardLine,"stroke")
                add("UIPadding",{PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14)},card)
                add("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},card)
                local authorId=tostring(post.authorId or "")
                local authorName=tostring(post.author or "Desconocido")
                local header=add("Frame",{Name="PostHeader",Size=UDim2.new(1,0,0,36),BackgroundTransparency=1,LayoutOrder=1},card)
                -- 20/12: reportar (tocar 2 veces). Con 5 reportes el servidor la oculta del feed
                if authorId~=tostring(player.UserId) and type(post.id)=="string" and #post.id==36 then
                    local flag=add("TextButton",{Name="ReportButton",Size=UDim2.fromOffset(34,34),Position=UDim2.new(1,-34,0,1),
                        BackgroundTransparency=1,Text="⚑",TextColor3=Color3.fromRGB(170,170,180),Font=Enum.Font.GothamBold,TextSize=18,AutoButtonColor=true},header)
                    style(flag,"dim")
                    local armed,sent=false,false
                    flag.MouseButton1Click:Connect(function()
                        if sent then return end
                        if not armed then
                            armed=true
                            say("Tocá la bandera otra vez para reportar esta publicación.","Tap the flag again to report this post.")
                            task.delay(4,function() armed=false end)
                            return
                        end
                        sent=true
                        task.spawn(function()
                            local okR,res=pcall(call,"POST","/posts/"..post.id.."/report",{userId=tostring(player.UserId),reason="Reportado desde Yin Yang"})
                            if okR and type(res)=="table" and (res.reported or res.duplicate) then
                                if res.duplicate then say("Ya habías reportado esta publicación.","You already reported this post.")
                                else say("Reporte enviado. Gracias.","Report sent. Thanks.") end
                                flag.TextColor3=Color3.fromRGB(255,90,90)
                            else
                                sent=false
                                say("No se pudo enviar el reporte.","Couldn't send the report.")
                            end
                        end)
                    end)
                end
                local avatar=add("ImageLabel",{Name="AuthorAvatar",Size=UDim2.fromOffset(36,36),Position=UDim2.fromOffset(0,0),
                    BackgroundTransparency=0.45,Image=authorId:match("^%d+$") and ("rbxthumb://type=AvatarHeadShot&id="..authorId.."&w=150&h=150") or ""},header)
                add("UICorner",{CornerRadius=UDim.new(1,0)},avatar);style(avatar,"card")
                local whenEs,whenEn=ago(post.createdAt)
                local authorLabel=add("TextLabel",{Name="AuthorName",Size=UDim2.new(1,-84,whenEs and 0.55 or 1,0),Position=UDim2.fromOffset(46,0),
                    BackgroundTransparency=1,Text="@"..authorName,RichText=false,TextTruncate=Enum.TextTruncate.AtEnd,
                    TextColor3=Color3.fromRGB(240,240,245),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},header)
                style(authorLabel,"text")
                if whenEs then
                    local when=add("TextLabel",{Name="PostDate",Size=UDim2.new(1,-46,0.45,0),Position=UDim2.new(0,46,0.55,0),
                        BackgroundTransparency=1,Text=T(whenEs,whenEn),TextColor3=Color3.fromRGB(170,170,180),Font=Enum.Font.Gotham,
                        TextSize=11,TextXAlignment=Enum.TextXAlignment.Left},header)
                    when:SetAttribute("TextSpanish",whenEs);when:SetAttribute("TextEnglish",whenEn);style(when,"dim")
                end

                local titleLabel=add("TextLabel",{Name="PostTitle",Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2,
                    BackgroundTransparency=1,Text=tostring(post.title or ""),RichText=false,TextWrapped=true,
                    TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},card)
                style(titleLabel,"text")

                local detailLabel=add("TextLabel",{Name="PostDescription",Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=3,
                    BackgroundTransparency=1,Text=tostring(post.description or ""),Visible=tostring(post.description or "")~="",RichText=false,TextWrapped=true,
                    TextYAlignment=Enum.TextYAlignment.Top,TextColor3=Color3.fromRGB(235,235,239),
                    Font=Enum.Font.Gotham,TextSize=15,LineHeight=1.2,TextXAlignment=Enum.TextXAlignment.Left},card)
                style(detailLabel,"text")
                -- 21/12 (Nick: "no muestra para qué pestaña es la configuración"): en Ajustes se ve de qué pestaña(s) son.
                -- Sale de las claves guardadas ("Move::Velocidad" -> Move), así sirve también para publicaciones viejas.
                if post.category=="config" and type(post.data)=="table" then
                    local es,en
                    if post.data.kind=="stats" and type(post.data.sliders)=="table" then
                        local seen,tabs={},{}
                        for id in pairs(post.data.sliders) do
                            local tab=tostring(id):match("^(.-)::")
                            if tab and tab~="" and not seen[tab] then seen[tab]=true;tabs[#tabs+1]=tab end
                        end
                        table.sort(tabs)
                        if #tabs>0 then
                            local shown=table.concat(tabs,", ",1,math.min(#tabs,3))..(#tabs>3 and (" +"..(#tabs-3)) or "")
                            es=(#tabs==1 and "Pestaña: " or "Pestañas: ")..shown
                            en=(#tabs==1 and "Tab: " or "Tabs: ")..shown
                        end
                    elseif post.data.kind==nil then
                        es,en="Ajustes de la interfaz","Interface settings"
                    end
                    if es then
                        local chip=add("TextLabel",{Name="PostTabs",Size=UDim2.new(0,0,0,24),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=4,
                            BackgroundTransparency=0.15,BackgroundColor3=Color3.fromRGB(40,40,48),Text="  "..T(es,en).."  ",RichText=false,
                            TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=12},card)
                        add("UICorner",{CornerRadius=UDim.new(1,0)},chip)
                        chip:SetAttribute("TextSpanish","  "..es.."  ");chip:SetAttribute("TextEnglish","  "..en.."  ")
                        style(chip,"button")
                    end
                end
                -- 20/12: temas: los colores en circulitos (como en la pestaña Temas)
                local palette=post.category=="theme" and type(post.data)=="table" and type(post.data.theme)=="table" and type(post.data.theme.Palette)=="table" and post.data.theme.Palette or nil
                if palette then
                    local dots=add("Frame",{Name="PostPalette",Size=UDim2.new(1,0,0,22),BackgroundTransparency=1,LayoutOrder=4},card)
                    local x=0
                    for _,key in ipairs({"Background","Secondary","AccentOff","Accent","ToggleOn","Text"}) do
                        local c=palette[key]
                        if type(c)=="table" and tonumber(c[1]) and tonumber(c[2]) and tonumber(c[3]) then
                            local dot=add("Frame",{Size=UDim2.fromOffset(20,20),Position=UDim2.fromOffset(x,1),BorderSizePixel=0,
                                BackgroundColor3=Color3.fromRGB(math.clamp(c[1],0,255),math.clamp(c[2],0,255),math.clamp(c[3],0,255))},dots)
                            add("UICorner",{CornerRadius=UDim.new(1,0)},dot)
                            local ring=add("UIStroke",{Thickness=1,Transparency=0.5},dot);style(ring,"stroke")
                            x=x+26
                        end
                    end
                end

                local isLogo=post.category=="other" and type(post.data)=="table" and post.data.kind=="logo" and type(post.data.logo)=="string"
                -- logo sin imagen propia: se muestra la primera capa del logo
                if isLogo and not hasImage then
                    local okL,dec=pcall(function() return http:JSONDecode(post.data.logo:match("^YYLOGO1:(.+)$") or "") end)
                    local first=okL and type(dec)=="table" and type(dec.Layers)=="table" and type(dec.Layers[1])=="table" and tostring(dec.Layers[1].Image or "") or ""
                    if first:match("^rbxassetid://%d+$") or first:match("^rbxthumb://") then
                        local prev=add("ImageLabel",{Name="LogoPreview",Size=UDim2.fromOffset(72,72),LayoutOrder=5,BackgroundTransparency=1,
                            Image=first,ScaleType=Enum.ScaleType.Fit},card)
                    end
                end
                if hasImage then
                    local thumb=add("ImageLabel",{Name="PostImage",Size=UDim2.new(1,0,0,170),LayoutOrder=5,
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
                local entry={card=card,idx=card.LayoutOrder,mine=authorId==tostring(player.UserId),likes=math.max(0,tonumber(post.likes) or 0),
                    text=string.lower(tostring(post.title or "").." "..tostring(post.description or "").." "..authorName)}
                searchableCards[#searchableCards+1]=entry
                local isCode=post.category=="toggle" and type(post.data)=="table" and type(post.data.action)=="table" and post.data.action.type=="code"
                local myToken=type(post.id)=="string" and ownerTokens[post.id] or nil
                local canDelete=(adminKey or myToken) and type(post.id)=="string" and post.id:match("^[%da-fA-F%-]+$") and #post.id==36
                local actionRow=add("Frame",{Name="PostActions",Size=UDim2.new(1,0,0,40),BackgroundTransparency=1,LayoutOrder=6},card)
                local likeButton=add("TextButton",{Name="LikeButton",Size=UDim2.fromOffset(88,40),BackgroundTransparency=1,
                    Text="",AutoButtonColor=true},actionRow)
                local heart=add("ImageLabel",{Name="LikeHeart",Size=UDim2.fromOffset(22,22),Position=UDim2.fromOffset(2,9),
                    BackgroundTransparency=1,Image="rbxassetid://116559368303288"},likeButton)
                local countLabel=add("TextLabel",{Name="LikeCount",Size=UDim2.new(1,-31,1,0),Position=UDim2.fromOffset(31,0),
                    BackgroundTransparency=1,Text="0",TextColor3=Color3.fromRGB(225,225,225),Font=Enum.Font.GothamBold,
                    TextSize=13,TextXAlignment=Enum.TextXAlignment.Left},likeButton)
                local liked=post.liked==true
                local count=math.max(0,tonumber(post.likes) or 0)
                style(countLabel,"text")
                -- 20/12: cuantas veces se aplico (cada usuario cuenta una vez)
                local applies=math.max(0,tonumber(post.applies) or 0)
                local appliesLabel=add("TextLabel",{Name="ApplyCount",Size=UDim2.fromOffset(70,40),Position=UDim2.fromOffset(92,0),
                    BackgroundTransparency=1,Text="✓ "..applies,TextColor3=Color3.fromRGB(200,200,205),Font=Enum.Font.GothamBold,
                    TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Visible=post.category~="other" or isLogo},actionRow)
                style(appliesLabel,"dim")
                local function paintLike()
                    entry.likes=count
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
                        else say("No se pudo actualizar el like. Intentá de nuevo.","Couldn't update the like. Try again.") end
                    end)
                end)
                if post.category~="other" or isLogo then
                    local apply=button(isCode and "Ver código" or (isLogo and "Usar logo" or "Aplicar"),isCode and "View code" or (isLogo and "Use logo" or "Apply"),actionRow)
                    apply.Name="PostApply";apply.Size=UDim2.fromOffset(112,38);apply.Position=UDim2.new(1,canDelete and -230 or -112,0,1)
                    apply.BackgroundTransparency=0.14;apply.TextSize=13;style(apply,"accent")
                    -- 20/12: "Probar" un tema: se aplica unos segundos y vuelve el tuyo
                    if post.category=="theme" and type(opts.preview)=="function" then
                        local try=button("Probar","Try",actionRow)
                        try.Name="PostTry";try.Size=UDim2.fromOffset(100,38);try.Position=UDim2.new(1,(canDelete and -230 or -112)-106,0,1);try.TextSize=13
                        try.MouseButton1Click:Connect(function()
                            local okP,res,why=pcall(opts.preview,post.category,post.data)
                            if okP and res then say("Probando el tema 6 segundos...","Trying the theme for 6 seconds...")
                            else local w=okP and type(why)=="string" and why or "No se pudo probar." say(w,w) end
                        end)
                    end
                    apply.MouseButton1Click:Connect(function()
                        if isCode then
                            if type(opts.inspectToggle)~="function" then say("Código no disponible.","Code not available.");return end
                            local okInspect,safe=pcall(opts.inspectToggle,post.data)
                            if not okInspect or not safe or not safe.action or type(safe.action.code)~="string" then say("Código inválido.","Invalid code.");return end
                            codeViewer.Text=safe.action.code;codeViewer.Visible=true;copyCode.Visible=true;hideCode.Visible=true
                            say("Revisá el código antes de usarlo. El autor no está verificado.","Review the code before using it. The author is not verified.")
                            return
                        end
                        if type(opts.apply)~="function" then say("Aplicar todavía no está disponible.","Apply is not available yet.");return end
                        local okApply,result,reason=pcall(opts.apply,post.category,post.data,post.title)
                        if okApply and result~=false and type(post.id)=="string" and #post.id==36 then
                            task.spawn(function()
                                local okA,res=pcall(call,"POST","/posts/"..post.id.."/apply",{userId=tostring(player.UserId)})
                                if okA and type(res)=="table" and tonumber(res.applies) and appliesLabel.Parent then
                                    applies=math.max(0,tonumber(res.applies));appliesLabel.Text="✓ "..applies
                                end
                            end)
                        end
                        if okApply and result~=false then if type(reason)=="string" then say(reason,reason) else say("Aplicado.","Applied.") end
                        elseif okApply and type(reason)=="string" then say(reason,reason) else say("No se pudo aplicar.","Couldn't apply.") end
                    end)
                end
                if canDelete then
                    local remove=button("Eliminar","Delete",actionRow)
                    remove.Size=UDim2.fromOffset(112,38)
                    remove.Position=UDim2.new(1,-112,0,1)
                    local confirmDelete=false
                    remove.MouseButton1Click:Connect(function()
                        if busy or not (adminKey or myToken) then return end
                        if not confirmDelete then
                            confirmDelete=true
                            tr(remove,"¿Eliminar?","Delete?")
                            say("Tocá otra vez para eliminar esta publicación.","Tap again to delete this post.")
                            return
                        end
                        busy=true
                        say("Eliminando publicación...","Deleting post...")
                        local secret=not myToken and adminKey or nil
                        task.spawn(function()
                            local okDelete,result=pcall(call,"DELETE","/posts/"..post.id,nil,secret,myToken)
                            if okDelete and type(result)=="table" and result.deleted==true and myToken then ownerTokens[post.id]=nil;saveTokens() end
                            if not root.Parent then return end
                            busy=false
                            if okDelete and type(result)=="table" and result.deleted==true then
                                if card.Parent then card:Destroy() end
                                say("Publicación eliminada.","Post deleted.")
                                showPosts()
                            else
                                say("No se pudo eliminar.","Couldn't delete.")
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
    local categories={{"Temas","theme","Themes"},{"Ajustes","config","Settings"},{"+","compose","+"},{"Toggles","toggle","Toggles"},{"Otros","other","Other"}}
    local navButtons={}
    for i,item in ipairs(categories) do
        local b=Instance.new("TextButton");b.Name="CommunityNav"..i;b.Size=UDim2.new(.2,-2,1,-8);b.Position=UDim2.new((i-1)*.2,1,0,4)
        b.BackgroundColor3=item[2]=="compose" and Color3.fromRGB(158,72,210) or Color3.fromRGB(38,35,48)
        b.Text=T(item[1],item[3]);b:SetAttribute("TextSpanish",item[1]);b:SetAttribute("TextEnglish",item[3]);b.TextColor3=Color3.fromRGB(255,255,255);b.Font=Enum.Font.GothamBold;b.TextSize=item[2]=="compose" and 26 or 12;b.ZIndex=31;b.Parent=nav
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
    local function paintChips()
        for _,c in ipairs(categoryChips) do style(c.button,c.id==category and "accent" or "button") end
    end
    local function setCategory(id)
        category=id
        paintChips()
        statsGroupButton.Visible=category=="config"
        modeButton.Visible=category=="toggle";builtinButton.Visible=category=="toggle" and mode=="builtin";codeBox.Visible=category=="toggle" and mode=="code"
        logoButton.Visible=category=="logo"
        codeViewer.Text="";codeViewer.Visible=false;copyCode.Visible=false;hideCode.Visible=false
    end
    logoButton.MouseButton1Click:Connect(function()
        if type(opts.listLogos)~="function" then return end
        local ok,list=pcall(opts.listLogos)
        if not ok or type(list)~="table" or #list==0 then say("Todavía no creaste logos (pestaña Logo > Estudio).","You haven't made any logos yet (Logo tab > Studio).");return end
        logoIndex=logoIndex % #list + 1
        selectedLogo=list[logoIndex].id
        tr(logoButton,"Logo: "..tostring(list[logoIndex].name),"Logo: "..tostring(list[logoIndex].name))
        if name.Text:match("^%s*$") then name.Text=tostring(list[logoIndex].name) end
    end)
    for _,c in ipairs(categoryChips) do
        c.button.MouseButton1Click:Connect(function() if not busy then setCategory(c.id) end end)
    end
    paintChips()
    refresh.MouseButton1Click:Connect(function() showPosts() end)
    publish.MouseButton1Click:Connect(function()
        if busy then return end
        if type(opts.capture) ~= "function" then say("Publicar todavía no está disponible.","Publishing is not available yet."); return end
        if name.Text:match("^%s*$") then say("Escribí un nombre.","Write a name."); return end
        local action=mode=="visual" and {type="visual"} or (mode=="builtin" and {type="builtin",id=selectedBuiltin} or {type="code",code=codeBox.Text})
        if category=="config" then action={stats=true,group=statsGroup} end
        if category=="logo" then
            if not selectedLogo then say("Elegí cuál de tus logos compartir.","Pick which of your logos to share.") return end
            action={id=selectedLogo}
        end
        local ok,data,reason=pcall(opts.capture,category,action)
        if not ok or type(data) ~= "table" then if ok and type(reason)=="string" then say(reason,reason) else say("No se pudieron leer los ajustes.","Couldn't read the settings.") end; return end
        local encodedOk,encoded=pcall(function() return http:JSONEncode(data) end)
        if not encodedOk or #encoded>15000 then say("La selección es demasiado grande para publicar.","The selection is too big to publish.");return end
        local body={title=name.Text,description=description.Text,author=player.Name,authorId=tostring(player.UserId),
            category=category=="logo" and "other" or category,image=image.Text,data=data}
        busy=true
        say("Publicando...","Publishing...")
        task.spawn(function()
            local success,created=pcall(call,"POST","/posts",body)
            if success and type(created)=="table" and type(created.id)=="string" and type(created.ownerToken)=="string" then
                ownerTokens[created.id]=created.ownerToken;saveTokens()
            end
            if not root.Parent then return end
            busy=false
            if success then say("Publicado.","Published.") else say("No se pudo publicar. Revisá los datos.","Couldn't publish. Check the data.") end
            if success then filter=category=="logo" and "other" or category;showComposer(false);showPosts() end
        end)
    end)
    showPosts()
    return tab
end

        end)()
        local makeThemeAdapter = (function()
-- Adaptador de datos de temas. El host decide cómo guardar y aplicar.
return function(host)
    assert(type(host) == "table", "Falta adaptador de Yin-UI")
    local keys = {"Background", "Secondary", "AccentOff", "Text", "TextDim", "Stroke", "Accent", "ToggleOn"}
    local function cleanName(value)
        if type(value) ~= "string" or #value > 48 or value:find("[%c]") then return nil end
        value = value:match("^%s*(.-)%s*$")
        if value == "" then return nil end
        return value
    end
    local function image(value)
        if value == nil or value == "" then return "" end
        if type(value) ~= "string" or #value > 500 then return nil end
        if value:match("^%d+$") or value:match("^rbxassetid://%d+$") then return value end
        return nil
    end
    local function asset(value)
        if value == nil or value == "" then return "" end
        if type(value) ~= "string" or #value > 50 then return nil end
        if value:match("^%d+$") or value:match("^rbxassetid://%d+$") then return value end
        return nil
    end
    local function normalize(data)
        if type(data) ~= "table" or type(data.Palette) ~= "table" then return nil, "Paleta inválida" end
        local palette = {}
        for _, key in ipairs(keys) do
            local color = data.Palette[key]
            if type(color) ~= "table" then return nil, "Falta un color" end
            local copy = {}
            for i = 1, 3 do
                local value = color[i]
                if type(value) ~= "number" or value ~= value or value < 0 or value > 255 or value % 1 ~= 0 then
                    return nil, "Color inválido"
                end
                copy[i] = value
            end
            palette[key] = copy
        end
        local background = image(data.Background)
        local sound, video = asset(data.Sound), asset(data.Video)
        if background == nil or sound == nil or video == nil then return nil, "Recurso no compartible" end
        local volume = data.VideoVolume
        if volume ~= nil and (type(volume) ~= "number" or volume ~= volume or volume < 0 or volume > 1) then
            return nil, "Volumen inválido"
        end
        local icons, count = {}, 0
        if data.TabIcons ~= nil then
            if type(data.TabIcons) ~= "table" then return nil, "Íconos inválidos" end
            for key, value in pairs(data.TabIcons) do
                count = count + 1
                if count > 64 or type(key) ~= "string" or #key > 64 or key:find("[%c]") then return nil, "Íconos inválidos" end
                local id = asset(value)
                if id == nil then return nil, "Ícono no compartible" end
                icons[key] = id
            end
        end
        return {Palette=palette, Background=background, Sound=sound, Video=video,
            VideoLooped=data.VideoLooped ~= false, VideoVolume=volume or 0, TabIcons=icons}
    end
    local adapter = {}
    function adapter.capture(category)
        if category ~= "theme" then return nil, "Solo temas por ahora" end
        local name, data = host.getCurrentTheme()
        name = cleanName(name)
        if not name then return nil, "El tema no tiene nombre válido" end
        local safe, err = normalize(data)
        if not safe then return nil, err end
        return {version=1, name=name, theme=safe}
    end
    function adapter.apply(category, data)
        if category ~= "theme" or type(data) ~= "table" or data.version ~= 1 then return false, "Tema incompatible" end
        local name = cleanName(data.name)
        local safe, err = normalize(data.theme)
        if not name or not safe then return false, err or "Nombre inválido" end
        local base = "Comunidad - " .. name
        local candidate = base
        for i = 2, 1000 do
            if not host.themeExists(candidate) then break end
            candidate = base .. " (" .. i .. ")"
        end
        if host.themeExists(candidate) then return false, "No hay nombre disponible" end
        local ok, installed = pcall(host.installTheme, candidate, safe)
        if not ok or installed ~= true then return false, "No se pudo guardar" end
        local active, result = pcall(host.activateTheme, candidate)
        if not active or result == false then
            pcall(host.removeTheme, candidate)
            return false, "No se pudo aplicar"
        end
        return true, candidate
    end
    -- 20/12: "Probar": instala el tema como "Vista previa", lo activa y a los segundos vuelve al que tenias y lo borra
    function adapter.preview(data, seconds)
        if type(data) ~= "table" or data.version ~= 1 then return false, "Tema incompatible" end
        local safe, err = normalize(data.theme)
        if not safe then return false, err end
        local prev = host.getCurrentTheme()
        local temp = "Vista previa"
        if prev == temp then return false, "Ya estás probando un tema" end
        pcall(host.removeTheme, temp)
        local ok, installed = pcall(host.installTheme, temp, safe)
        if not ok or installed ~= true then return false, "No se pudo probar" end
        local active, result = pcall(host.activateTheme, temp)
        if not active or result == false then pcall(host.removeTheme, temp) return false, "No se pudo probar" end
        task.delay(seconds or 6, function()
            if host.getCurrentTheme() == temp and prev then pcall(host.activateTheme, prev) end
            pcall(host.removeTheme, temp)
        end)
        return true
    end
    return adapter
end

        end)()
        local makeImageResolver = (function()
-- Resuelve portadas de GitHub a assets locales; el host aporta el transporte.
return function(httpRequest)
    assert(type(httpRequest) == "function", "Falta transporte HTTP")
    local maxBytes = 2 * 1024 * 1024
    local function looksLikeImage(data, extension)
        if type(data) ~= "string" or #data < 12 or #data > maxBytes then return false end
        if extension == "png" then return data:sub(1, 8) == "\137PNG\r\n\26\n" end
        if extension == "jpg" or extension == "jpeg" then return data:sub(1, 3) == "\255\216\255" end
        if extension == "webp" then return data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" end
        return false
    end
    local function extensionOf(url)
        if type(url) ~= "string" or #url > 500 then return nil end
        if not url:match("^https://raw%.githubusercontent%.com/[%w_.%-]+/[%w_.%-]+/[%w%._%-%/]+$") then return nil end
        local ext = url:match("%.([%a]+)$")
        ext = ext and string.lower(ext)
        if ext == "png" or ext == "jpg" or ext == "jpeg" or ext == "webp" then return ext end
        return nil
    end
    return function(url)
        local ext = extensionOf(url)
        if not ext then return nil, "Enlace de imagen inválido" end
        if type(readfile) ~= "function" or type(writefile) ~= "function"
            or type(isfile) ~= "function" or type(getcustomasset) ~= "function" then
            return nil, "El ejecutor no admite caché de imágenes"
        end
        local hash = 5381
        for i = 1, #url do hash = (hash * 33 + string.byte(url, i)) % 4294967296 end
        local directory = type(isfolder) == "function" and type(makefolder) == "function"
        local prefix = directory and "yycommunity/img_" or "yycommunity_img_"
        local file = prefix .. string.format("%08x", hash) .. "." .. ext
        local meta = file .. ".txt"
        local cached = false
        pcall(function()
            if isfile(file) and isfile(meta) and readfile(meta) == url then
                cached = looksLikeImage(readfile(file), ext)
            end
        end)
        if not cached then
            local ok, response = pcall(httpRequest, {Url=url, Method="GET"})
            if not ok or type(response) ~= "table" then return nil, "No se pudo descargar" end
            local status = tonumber(response.StatusCode or response.Status or 0) or 0
            local data = response.Body
            if status < 200 or status >= 300 or not looksLikeImage(data, ext) then return nil, "Imagen inválida o demasiado grande" end
            local saved = pcall(function()
                if directory and not isfolder("yycommunity") then makefolder("yycommunity") end
                writefile(file, data)
                writefile(meta, url)
            end)
            if not saved then return nil, "No se pudo guardar la imagen" end
        end
        local ok, result = pcall(getcustomasset, file)
        if not ok or type(result) ~= "string" or result == "" then return nil, "No se pudo abrir la imagen" end
        return result
    end
end

        end)()
        local makeConfigAdapter = (function()
-- Ajustes visuales portables; no incluye favoritos, teclas ni datos personales.
return function(window)
    assert(type(window) == "table", "Falta ventana")
    local effects={Off=true,WhiteCyan=true,WhitePink=true,Rainbow=true,CatRainbow=true,RainbowDarkWhite=true,
        ErisRainbow=true,ShylfieRainbow=true,SukunaRainbow=true,NeonPulse=true,GoldenShine=true,
        FireEffect=true,IceBlue=true,PurpleGlow=true,MatrixGreen=true,RainbowFast=true,Sunset=true,
        Aurora=true,Ocean=true,CottonCandy=true,Lava=true,Galaxy=true,Mint=true,Vaporwave=true,
        Sakura=true,Toxic=true,Christmas=true,Chrome=true,Electric=true,Heartbeat=true}
    local function valid(data)
        return type(data) == "table" and data.version == 1
            and (data.size == "Small" or data.size == "Large")
            and (data.iconLayout == "Original" or data.iconLayout == "Carousel")
            and (data.effect == nil or (type(data.effect)=="string" and effects[data.effect]==true))
    end
    -- Usa los mismos identificadores y sufijos que Place Stats / Export Stats.
    local function statsMap()
        local seen, list = {}, {}
        for _,entry in ipairs(window._GlobalOptionRegistry or {}) do
            if entry.Kind=="Slider" and type(entry.GetValue)=="function" and type(entry.SetValue)=="function" then
                local base=tostring(entry.Id)
                seen[base]=(seen[base] or 0)+1
                local id=seen[base]>1 and (base.."#"..seen[base]) or base
                list[#list+1]={id=id,tab=base:match("^(.-)::") or base,entry=entry}
            end
        end
        return list
    end
    local function finite(v) return type(v)=="number" and v==v and v~=math.huge and v~=-math.huge end
    return {
        groups = function()
            local seen,groups={},{}
            for _,item in ipairs(statsMap()) do
                if not seen[item.tab] then seen[item.tab]=true;groups[#groups+1]=item.tab end
            end
            return groups
        end,
        capture = function(action)
            if type(action)=="table" and action.stats==true then
                local sliders,count={},0
                for _,item in ipairs(statsMap()) do
                    if action.group==nil or item.tab==action.group then
                        local ok,value=pcall(item.entry.GetValue)
                        if ok and finite(value) then sliders[item.id]=value;count=count+1 end
                    end
                end
                if count==0 then return nil,"No hay ajustes disponibles en la selección." end
                return {kind="stats",version=1,sliders=sliders}
            end
            local data = {version=1, size=window.LibrarySizeMode or "Small", iconLayout=window.TabIconLayout or "Original"}
            if effects[window.CurrentTextEffect] then data.effect=window.CurrentTextEffect end
            if not valid(data) then return nil, "Ajustes incompatibles" end
            return data
        end,
        apply = function(data)
            if type(data)=="table" and data.kind=="stats" and data.version==1 and type(data.sliders)=="table" then
                local byId={}
                for _,item in ipairs(statsMap()) do byId[item.id]=item.entry end
                local applied,skipped=0,0
                for id,raw in pairs(data.sliders) do
                    local entry=byId[id]
                    local value=type(raw)=="number" and raw or nil
                    if entry and finite(value) then
                        local lo,hi=tonumber(entry.Min),tonumber(entry.Max)
                        if lo and hi then value=math.max(lo,math.min(hi,value)) end
                        if pcall(entry.SetValue,value) then applied=applied+1 else skipped=skipped+1 end
                    else skipped=skipped+1 end
                end
                if applied==0 then return false,"No hay ajustes compatibles para aplicar." end
                return true,tostring(applied).." ajuste(s) aplicado(s)"..(skipped>0 and (" · "..skipped.." omitido(s)") or "")
            end
            if not valid(data) then return false, "Ajustes incompatibles" end
            if type(window.SetLibraryVersion) ~= "function" or type(window.SetTabIconLayout) ~= "function" then
                return false, "Ajustes no disponibles"
            end
            if data.effect ~= nil and type(window.SetTextEffect) ~= "function" then return false,"Efecto no disponible" end
            local oldSize, oldLayout, oldEffect = window.LibrarySizeMode, window.TabIconLayout, window.CurrentTextEffect
            local ok = pcall(function()
                window:SetLibraryVersion(data.size == "Large")
                window:SetTabIconLayout(data.iconLayout)
                if data.effect then window:SetTextEffect(data.effect) end
            end)
            if not ok then
                pcall(window.SetLibraryVersion, window, oldSize == "Large")
                pcall(window.SetTabIconLayout, window, oldLayout or "Original")
                if data.effect and effects[oldEffect] then pcall(window.SetTextEffect,window,oldEffect) end
                return false, "No se pudieron aplicar los ajustes"
            end
            return true
        end,
    }
end

        end)()
        local makeToggleAdapter = (function()
-- Los toggles compartidos son datos; el código nunca se ejecuta al importarlos.
return function(host)
    assert(type(host)=="table" and type(host.sanitizeDesign)=="function", "Falta adaptador de diseño")
    local function clean(data)
        if type(data)~="table" or data.kind~="toggle" or data.version~=1 or type(data.action)~="table" then
            return nil, "Toggle incompatible"
        end
        local ok,design=pcall(host.sanitizeDesign,data.design)
        if not ok or type(design)~="table" then return nil, "Diseño inválido" end
        local action=data.action
        if action.type=="visual" then
            return {kind="toggle",version=1,design=design,action={type="visual"}}
        elseif action.type=="builtin" then
            if type(action.id)~="string" or #action.id<1 or #action.id>200 or action.id:find("[%c]") then return nil,"Función inválida" end
            return {kind="toggle",version=1,design=design,action={type="builtin",id=action.id}}
        elseif action.type=="code" then
            if type(action.code)~="string" or #action.code<1 or #action.code>8000 or action.code:find("%z") then return nil,"Código inválido" end
            return {kind="toggle",version=1,design=design,action={type="code",code=action.code}}
        end
        return nil,"Función desconocida"
    end
    local adapter={}
    function adapter.capture(action)
        if type(host.captureDesign)~="function" then return nil,"Diseño no disponible" end
        local ok,design=pcall(host.captureDesign)
        if not ok then return nil,"No se pudo leer el diseño" end
        return clean({kind="toggle",version=1,design=design,action=action})
    end
    function adapter.inspect(data)
        return clean(data)
    end
    function adapter.apply(data,title)
        local value,err=clean(data)
        if not value then return false,err end
        if value.action.type=="code" then return false,"Revisá y copiá el código antes de usarlo" end
        if value.action.type=="builtin" and (type(host.hasBuiltin)~="function" or not host.hasBuiltin(value.action.id)) then
            return false,"Esta función no está disponible"
        end
        if type(host.applyDesign)~="function" then return false,"Diseño no disponible" end
        local ok,result=pcall(host.applyDesign,value.design,value.action,title)
        if not ok or result~=true then return false,"No se pudo instalar" end
        return true
    end
    return adapter
end

        end)()
        local makeToggleStore = (function()
-- Solo guarda referencias a funciones existentes; nunca guarda ni ejecuta código.
return function(host)
    assert(type(host)=="table" and type(host.load)=="function" and type(host.save)=="function" and type(host.create)=="function")
    local ok,loaded,items=pcall(host.load)
    local writable=ok and loaded==true and type(items)=="table"
    local records,created={},{}
    local function valid(id,title)
        return type(id)=="string" and #id>0 and #id<=200 and not id:find("[%c]")
            and type(title)=="string" and #title>0 and #title<=60 and not title:find("[%c]")
    end
    local function same(a,id,title) return a.id==id and a.title==title end
    local function key(id,title) return id.."\0"..title end
    if writable then
        if #items>100 then writable=false end
        for k in pairs(items) do
            if type(k)~="number" or k%1~=0 or k<1 or k>#items then writable=false;break end
        end
        local seen,titles={},{}
        for _,v in ipairs(items) do
            if type(v)~="table" or not valid(v.id,v.title) or seen[key(v.id,v.title)] or titles[v.title] then writable=false;break end
            seen[key(v.id,v.title)]=true;titles[v.title]=true;records[#records+1]={id=v.id,title=v.title}
        end
    end
    if not writable then records={} end
    local function save()
        if not writable then return false end
        local okSave,result=pcall(host.save,records)
        return okSave and result==true
    end
    local store={}
    function store.restore()
        if not writable then return end
        for _,item in ipairs(records) do
            local k=key(item.id,item.title)
            if not created[k] then
                created[k]=true
                local made,result=pcall(host.create,item.id,item.title)
                if not made or result~=true then created[k]=nil end
            end
        end
    end
    function store.install(id,title)
        if not writable or not valid(id,title) then return false end
        for _,item in ipairs(records) do
            if same(item,id,title) then store.restore();return created[key(id,title)]==true end
            if item.title==title then return false end
        end
        if #records>=100 then return false end
        records[#records+1]={id=id,title=title}
        if not save() then table.remove(records);return false end
        store.restore()
        if not created[key(id,title)] then
            table.remove(records);save();return false
        end
        return true
    end
    function store.forget(id,title)
        if not writable then return false end
        for i,item in ipairs(records) do
            if same(item,id,title) then
                table.remove(records,i)
                if not save() then table.insert(records,i,item);return false end
                return true
            end
        end
        return false
    end
    return store
end

        end)()
        local makeHooks = (function()
-- Conecta el registro privado de Yin-UI al adaptador de temas.
-- La integración debe aportar persistencia con confirmación de escritura.
return function(runtime)
    assert(type(runtime) == "table", "Falta registro de Yin-UI")
    for _, name in ipairs({"currentName", "paletteToArray", "applyRuntime", "clearRuntime", "persist", "setTheme"}) do
        assert(type(runtime[name]) == "function", "Falta función: " .. name)
    end
    assert(type(runtime.customThemes) == "table" and type(runtime.customOrder) == "table", "Falta registro de temas personalizados")
    assert(type(runtime.palettes) == "table", "Faltan paletas")
    local keys = {"Background", "Secondary", "AccentOff", "Text", "TextDim", "Stroke", "Accent", "ToggleOn"}
    local function removeOrder(name)
        for i = #runtime.customOrder, 1, -1 do
            if runtime.customOrder[i] == name then table.remove(runtime.customOrder, i) end
        end
    end
    local function refresh()
        if type(runtime.refresh) == "function" then pcall(runtime.refresh) end
    end
    local host = {}
    function host.getCurrentTheme()
        local name = runtime.currentName()
        if type(name) ~= "string" then return nil, nil end
        local custom = runtime.customThemes[name]
        if custom then return name, custom end
        local source = runtime.palettes[name]
        if type(source) ~= "table" then return nil, nil end
        local out = {}
        for _, key in ipairs(keys) do
            local ok, value = pcall(runtime.paletteToArray, source[key])
            if not ok or type(value) ~= "table" then return nil, nil end
            out[key] = value
        end
        local background = type(runtime.backgrounds) == "table" and runtime.backgrounds[name] or ""
        local video = type(runtime.videos) == "table" and runtime.videos[name] or nil
        local sound = type(runtime.sounds) == "table" and runtime.sounds[name] or ""
        local icons = type(runtime.icons) == "table" and runtime.icons[name] or nil
        return name, {Palette=out, Background=background or "", Sound=sound or "",
            Video=type(video) == "table" and video.Id or "",
            VideoLooped=type(video) ~= "table" or video.Looped ~= false,
            VideoVolume=type(video) == "table" and video.Volume or 0,
            TabIcons=icons}
    end
    function host.themeExists(name)
        return runtime.customThemes[name] ~= nil or runtime.palettes[name] ~= nil
    end
    function host.installTheme(name, data)
        if host.themeExists(name) then return false end
        local applied, result = pcall(runtime.applyRuntime, name, data)
        if not applied or result ~= true then pcall(runtime.clearRuntime, name); return false end
        runtime.customThemes[name] = data
        table.insert(runtime.customOrder, name)
        local saved, persisted = pcall(runtime.persist)
        if not saved or persisted ~= true then
            runtime.customThemes[name] = nil
            removeOrder(name)
            pcall(runtime.clearRuntime, name)
            return false
        end
        refresh()
        return true
    end
    function host.activateTheme(name)
        local ok, result = pcall(runtime.setTheme, name)
        return ok and result ~= false
    end
    function host.removeTheme(name)
        local previous = runtime.customThemes[name]
        if previous == nil then return false end
        local position
        for i, value in ipairs(runtime.customOrder) do if value == name then position = i; break end end
        runtime.customThemes[name] = nil
        removeOrder(name)
        pcall(runtime.clearRuntime, name)
        local ok, saved = pcall(runtime.persist)
        if not ok or saved ~= true then
            runtime.customThemes[name] = previous
            table.insert(runtime.customOrder, position or (#runtime.customOrder + 1), name)
            pcall(runtime.applyRuntime, name, previous)
            refresh()
            return false
        end
        refresh()
        return true
    end
    return host
end

        end)()
        local makePersist = (function()
-- Confirma escritura y lectura; conserva una copia previa antes de reemplazarla.
-- Las funciones se inyectan desde Yin-UI para poder comprobar su disponibilidad.
return function(io)
    assert(type(io) == "table" and type(io.path) == "string", "Falta ruta")
    for _, key in ipairs({"encode", "read", "write", "exists", "snapshot"}) do
        assert(type(io[key]) == "function", "Falta función: " .. key)
    end
    local path = io.path
    local backup = path .. ".comunidad.bak"
    local function read(pathname)
        local ok, value = pcall(io.read, pathname)
        if ok and type(value) == "string" then return value end
        return nil
    end
    local function writeChecked(pathname, value)
        local ok = pcall(io.write, pathname, value)
        return ok and read(pathname) == value
    end
    return function()
        local encoded, data = pcall(function() return io.encode(io.snapshot()) end)
        if not encoded or type(data) ~= "string" or data == "" then return false end
        local checked, present = pcall(io.exists, path)
        if not checked or type(present) ~= "boolean" then return false end
        local previous
        if present then
            previous = read(path)
            if not previous or not writeChecked(backup, previous) then return false end
        end
        if writeChecked(path, data) then return true end
        if previous then writeChecked(path, previous) end
        return false
    end
end

        end)()
        local attachBridge = (function()
-- Une los componentes de Comunidad con el registro de temas de una ventana Yin-UI.
-- El código que vive dentro de CreateWindow entrega las funciones privadas necesarias.
return function(deps)
    assert(type(deps) == "table" and type(deps.window) == "table", "Falta ventana")
    assert(type(deps.makeThemeAdapter) == "function", "Falta adaptador de temas")
    assert(type(deps.makeImageResolver) == "function", "Falta resolutor de imágenes")
    assert(type(deps.createTab) == "function", "Falta interfaz de Comunidad")
    assert(type(deps.request) == "function", "El ejecutor no admite HTTP")
    assert(type(deps.apiUrl) == "string" and deps.apiUrl ~= "", "Falta URL de Comunidad")
    for _, name in ipairs({"getCurrentTheme", "themeExists", "installTheme", "activateTheme", "removeTheme"}) do
        assert(type(deps[name]) == "function", "Falta función de temas: " .. name)
    end
    local adapter = deps.makeThemeAdapter({
        getCurrentTheme = deps.getCurrentTheme,
        themeExists = deps.themeExists,
        installTheme = deps.installTheme,
        activateTheme = deps.activateTheme,
        removeTheme = deps.removeTheme,
    })
    local resolve = deps.makeImageResolver(deps.request)
    local config = type(deps.makeConfigAdapter) == "function" and deps.makeConfigAdapter(deps.window) or nil
    local toggle = type(deps.makeToggleAdapter)=="function" and type(deps.toggleHost)=="table" and deps.makeToggleAdapter(deps.toggleHost) or nil
    local options = {
        apiUrl = deps.apiUrl,
        request = deps.request,
        getTheme = deps.getTheme,
        bindThemeRefresh = deps.bindThemeRefresh,
        bindNavIcon = deps.bindNavIcon,
        resolveImage = resolve,
        listBuiltins = deps.listBuiltins,
        configGroups = config and config.groups or nil,
        inspectToggle = function(data)
            if not toggle then return nil end
            return toggle.inspect(data)
        end,
        -- 20/12: logos flotantes propios (IconCatalog.Custom del Estudio de logos)
        listLogos = function()
            local C = IconCatalog and IconCatalog.Custom
            local out = {}
            if C then for _, id in ipairs(C.Order) do local r = C.Logos[id]; if r then out[#out + 1] = {id = id, name = r.Name} end end end
            return out
        end,
        capture = function(category, action)
            if category == "logo" then
                local C = IconCatalog and IconCatalog.Custom
                local rec = C and type(action) == "table" and C.Logos[action.id]
                if not rec then return nil, "Elegí un logo" end
                return {kind="logo", version=1, logo=C.Export(rec)}
            end
            if category == "other" then return {kind="other",version=1} end
            if category == "toggle" and toggle then return toggle.capture(action) end
            if category == "config" and config then return config.capture(action) end
            if category ~= "theme" then return nil, "Compartir configuraciones todavía no está disponible" end
            return adapter.capture(category)
        end,
        preview = function(category, data)
            if category ~= "theme" or type(adapter.preview) ~= "function" then return false, "Solo temas" end
            return adapter.preview(data, 6)
        end,
        apply = function(category, data, title)
            if category == "other" and type(data) == "table" and data.kind == "logo" then
                local C = IconCatalog and IconCatalog.Custom
                if not C then return false, "Logos no disponibles" end
                local rec = C.Import(data.logo)
                if not rec then return false, "Logo inválido" end
                local _, why = C.Put(rec)
                if why == "max" then return false, "Llegaste al máximo de logos propios" end
                local key = C.Key(rec.Id)
                SavedConfig.SelectedLogoIcon = key
                pcall(SaveConfig)
                pcall(ApplyLogoIcon, key)
                pcall(function() LP.studio.RefreshCards() end)
                return true, "Logo agregado a tus logos y puesto"
            end
            if category == "toggle" and toggle then return toggle.apply(data,title) end
            if category == "config" and config then return config.apply(data) end
            if category ~= "theme" then return false, "Aplicar configuraciones todavía no está disponible" end
            return adapter.apply(category, data)
        end,
    }
    return deps.createTab(deps.window, options)
end

        end)()

        local settings = type(options.Comunidad) == "table" and options.Comunidad or {}
        local communityUrl = settings.apiUrl or "https://yin-comunidad-api.pixel-aventura.workers.dev"
        local httpRequest = settings.request or (syn and syn.request) or (http and http.request) or fluxus_request or http_request or request
        assert(type(httpRequest) == "function", "El ejecutor no admite HTTP")
        assert(type(communityUrl) == "string" and communityUrl ~= "", "Falta URL de Comunidad")
        local persist = function() return false end
        if type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function" then
            persist = makePersist({path=CUSTOM_THEMES_FILE, read=readfile, write=writefile, exists=isfile,
                encode=function(value) return HttpService:JSONEncode(value) end,
                snapshot=function() return {Themes=CustomThemes, Order=CustomThemeOrder} end})
        end
        local host = makeHooks({
            customThemes=CustomThemes, customOrder=CustomThemeOrder, palettes=ThemePalettes,
            backgrounds=ThemeBackgroundImages, videos=ThemeBackgroundVideos,
            sounds=ThemeClickSounds, icons=ThemeTabIcons,
            currentName=function() return Window.CurrentTheme end,
            paletteToArray=colorToArray, applyRuntime=applyCustomThemeToRuntime,
            clearRuntime=function(name)
                ThemePalettes[name]=nil; ThemeBackgroundImages[name]=nil; ThemeBackgroundVideos[name]=nil
                ThemeClickSounds[name]=nil; ThemeTabIcons[name]=nil
            end,
            persist=persist,
            setTheme=function(name) Window:SetTheme(name); return Window.CurrentTheme == name end,
            refresh=function() if Window._RefreshCommunityThemes then Window._RefreshCommunityThemes() end end,
        })
        host.window=Window; host.apiUrl=communityUrl; host.request=httpRequest
        host.makeThemeAdapter=makeThemeAdapter; host.makeImageResolver=makeImageResolver
        host.makeConfigAdapter=makeConfigAdapter; host.createTab=makeCommunityTab
        host.getTheme=function()return Theme end
        local navIcons={}
        local function refreshNavIcons()
            for _,item in ipairs(navIcons) do
                local source
                for _,tab in pairs(Window.Tabs or {}) do
                    if (tab.NameEnglish==item.en or tab.NameSpanish==item.es) and tab.IconLabel then source=tab.IconLabel;break end
                end
                if source then
                    item.image.Image=source.Image;item.image.ImageColor3=source.ImageColor3
                    if item.source~=source then
                        item.source=source
                        source:GetPropertyChangedSignal("Image"):Connect(function()
                            if item.image.Parent and item.source==source then item.image.Image=source.Image;item.image.ImageColor3=source.ImageColor3 end
                        end)
                    end
                else
                    YinIcons.applyTab(item.image,item.en,item.es)
                end
            end
        end
        host.bindNavIcon=function(image,en,es)
            table.insert(navIcons,{image=image,en=en,es=es});refreshNavIcons()
        end
        host.bindThemeRefresh=function(refresh)
            local setTheme=Window.SetTheme
            Window.SetTheme=function(self,...)
                local result=setTheme(self,...)
                pcall(refresh);pcall(refreshNavIcons)
                return result
            end
        end
        host.makeToggleAdapter=makeToggleAdapter
        local studio=FloatingPillV5.Studio
        local installed
        local function findBuiltin(id)
            for _,entry in ipairs(Window._GlobalOptionRegistry or {}) do
                if entry.Tab~=Window.CommunityTab and entry.Id==id and entry.Kind=="Toggle" and type(entry.GetValue)=="function" and type(entry.SetValue)=="function" then return entry end
            end
        end
        host.listBuiltins=function()
            local result={}
            for _,entry in ipairs(Window._GlobalOptionRegistry or {}) do
                if entry.Tab~=Window.CommunityTab and entry.Kind=="Toggle" and type(entry.Id)=="string" and type(entry.GetValue)=="function" and type(entry.SetValue)=="function" then
                    table.insert(result,{id=entry.Id,name=entry.NameSpanish or entry.Id})
                end
            end
            return result
        end
        host.toggleHost={
            sanitizeDesign=function(data)
                if type(data)~="table" then return nil end
                return studio.Sanitize(data,false)
            end,
            captureDesign=function() return studio.Copy(studio.Data.Global) end,
            hasBuiltin=function(id) return findBuiltin(id)~=nil end,
            applyDesign=function(design,action,title)
                if type(readfile)~="function" or type(writefile)~="function" or type(isfile)~="function" then return false end
                local target=action.type=="builtin" and findBuiltin(action.id) or nil
                if action.type=="builtin" and not target then return false end
                local save=makePersist({path=studio.File,read=readfile,write=writefile,exists=isfile,
                    encode=function(value) return HttpService:JSONEncode(value) end,
                    snapshot=function() return {Version=1,Global=studio.Data.Global,Overrides=studio.Data.Overrides} end})
                local previous=studio.Copy(studio.Data.Global)
                studio.Data.Global=studio.Sanitize(design,false)
                if not save() then studio.Data.Global=previous;return false end
                studio.ApplyAll()
                if target then
                    local label=type(title)=="string" and title:sub(1,60) or "Toggle compartido"
                    if not installed or not installed.install(action.id,label) then
                        studio.Data.Global=previous;save();studio.ApplyAll();return false
                    end
                end
                return true
            end,
        }
        Window.CommunityTab=attachBridge(host)
        local installPath="yin_yang_community_toggles.json"
        installed=makeToggleStore({
            load=function()
                if type(isfile)~="function" or type(readfile)~="function" or type(writefile)~="function" then return false,{} end
                local ok,exists=pcall(isfile,installPath)
                if not ok then return false,{} end
                if not exists then return true,{} end
                local valid,data=pcall(function()return HttpService:JSONDecode(readfile(installPath))end)
                if not valid or type(data)~="table" or data.Version~=1 or type(data.Items)~="table" then return false,{} end
                return true,data.Items
            end,
            save=function(items)
                local save=makePersist({path=installPath,read=readfile,write=writefile,exists=isfile,
                    encode=function(value)return HttpService:JSONEncode(value)end,
                    snapshot=function()return {Version=1,Items=items}end})
                return save()
            end,
            create=function(id,label)
                local target=findBuiltin(id)
                local tab=Window.CommunityTab
                if not target or not tab or not Window.ScreenGui or not Window.ScreenGui.Parent then return false end
                local control,removeButton
                local ok=pcall(function()
                    control=tab:CreateFloatingToggle(label,label,target.GetValue(),function(value)target.SetValue(value)end)
                    removeButton=tab:CreateButton("Quitar al reiniciar: "..label,"Remove on restart: "..label,function()
                        if installed.forget(id,label) and removeButton then removeButton:Destroy() end
                    end)
                end)
                if not ok then
                    if control and control.Holder then pcall(function()control.Holder:Destroy()end) end
                    if removeButton then pcall(function()removeButton:Destroy()end) end
                    return false
                end
                return true
            end,
        })
        if type(Window._RegisterGlobalOption)=="function" then
            local register=Window._RegisterGlobalOption
            Window._RegisterGlobalOption=function(tab,data)
                register(tab,data)
                if tab~=Window.CommunityTab and type(data)=="table" and data.Kind=="Toggle" then
                    task.defer(function()if installed then installed.restore()end end)
                end
            end
        end
        installed.restore()
    end)
    if not okCommunity then warn("[Yin Comunidad] " .. tostring(communityError)) end
end
