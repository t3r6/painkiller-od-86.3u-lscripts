--============================================================================
-- Game Objects collection
--============================================================================
GObjects = Array:New()
GObjects.Tick2List = FastArray:New()
GObjects.Tick3List = FastArray:New()
GObjects.TickListActors = FastArray:New()
GObjects.TickListItems = FastArray:New()
GObjects.TickListRest = FastArray:New()
GObjects.RenderList = FastArray:New()
GObjects.RenderListWeapons = Array:New()
GObjects.RenderListQuads = Array:New()
GObjects.PostRenderList = FastArray:New()
GObjects.UpdateListActors = FastArray:New()
GObjects.UpdateListItems = FastArray:New()
GObjects.UpdateListRest = FastArray:New()
GObjects.SynchronizeList = FastArray:New()
GObjects.TimerList = Array:New()
GObjects.CheckPoints = FastArray:New()
GObjects.ObjNames = {}
Actors = FastArray:New() -- CActor
Actors.AliveList = FastArray:New()
--============================================================================
GObjects.ClassLists = {
	CAcousticEnv = FastArray:New(),
	CAction = FastArray:New(),
	CActor = Actors,
	CArea = FastArray:New(),
	CBillboard = FastArray:New(),
	CBox = FastArray:New(),
	CEnvironment = FastArray:New(),
	CItem = FastArray:New(),
	CLight = FastArray:New(),
	CMusicEnv = FastArray:New(),
	CObject = FastArray:New(),
	CParticleEnv = FastArray:New(),
	CParticleFX = FastArray:New(),
	CPlayer = FastArray:New(),
	CProcess = FastArray:New(),
	CSound = FastArray:New(),
	CSpawnPoint = FastArray:New(),
	CWeapon = FastArray:New()
}
--============================================================================
GObjects.PostRestoreList = Array:New()
GObjects.AfterLoadList = Array:New()
--============================================================================
function GObjects:Create(name,obj)
	_G[name] = obj
	obj._Name = name

	if obj.BaseObj == "" then obj.BaseObj = obj._Class end
	Array.Add(self,obj)
end
--============================================================================
function GObjects:Add(name,obj)
	_G[name] = obj
	obj._Name = name

	if obj.BaseObj == "" then obj.BaseObj = obj._Class end
	Array.Add(self,obj)

	obj:AddToTables()

	return obj
end
--============================================================================
function GObjects:Apply()
	local count = self.Count
	local elements = self.Elements
   	PMENU.SetLoadingScreenOverall( PMENU.GetLoadingScreenOverall() + count, 20 )
	for i=1,count do
		local o = elements[i]
		PMENU.LoadingProgress()
		if o._dontFirstApply then
			o._dontFirstApply = nil
		else
			o:Apply()
		end
	end
end
--============================================================================
function GObjects:AfterLoad()
	if Lev.AfterLoad then Lev:AfterLoad() end
	local count = self.AfterLoadList.Count
	local elements = self.AfterLoadList.Elements
	for i=1,count do
		elements[i]:AfterLoad()
	end
	self.AfterLoadList.Elements = {}
end
--============================================================================
function GObjects:Update()
	Lev:Update()

	luaProfiler_LOGIC3a()
	local updateActorsCount = self.UpdateListActors.Count
	local updateActorsElements = self.UpdateListActors.Elements
	for i=1,updateActorsCount do
		ENTITY.RemoveRagdollFromIntersectionSolver(updateActorsElements[i]._Entity)
	end
	if Player then
		ENTITY.RemoveFromIntersectionSolver(Player._Entity)
	end

	for i=updateActorsCount,1,-1 do
		updateActorsElements[i]:PreUpdate() -- sprawdzanie tylko widocznosci AI
	end

	for i=1,updateActorsCount do
		ENTITY.AddRagdollToIntersectionSolver(updateActorsElements[i]._Entity)
	end
	if Player then
		ENTITY.AddToIntersectionSolver(Player._Entity)
	end

	for i=updateActorsCount,1,-1 do
		updateActorsElements[i]:Update()
	end

	luaProfiler_LOGIC3b()
	local updateItemsCount = self.UpdateListItems.Count
	local updateItemsElements = self.UpdateListItems.Elements
	for i=updateItemsCount,1,-1 do
		updateItemsElements[i]:Update()
	end

	luaProfiler_LOGIC3c()
	local updateRestCount = self.UpdateListRest.Count
	local updateRestElements = self.UpdateListRest.Elements
	for i=updateRestCount,1,-1 do
		updateRestElements[i]:Update()
	end

	self:DeleteKilled()
end
--============================================================================
function GObjects:Tick(delta)
	self:DeleteKilled() -- after physics collision callbacks
	Lev:Synchronize()
	Lev:Tick(delta)

	local synchroCount = self.SynchronizeList.Count
	local synchroElements = self.SynchronizeList.Elements
	for i=synchroCount,1,-1 do
		synchroElements[i]:Synchronize()
	end

	luaProfiler_LOGIC2a()
	local tickActorsCount = self.TickListActors.Count
	local tickActorsElements = self.TickListActors.Elements
	for i=tickActorsCount,1,-1 do
		tickActorsElements[i]:Tick(delta)
	end
	luaProfiler_LOGIC2b()
	local tickItemsCount = self.TickListItems.Count
	local tickItemsElements = self.TickListItems.Elements
	for i=tickItemsCount,1,-1 do
		tickItemsElements[i]:Tick(delta)
	end
	luaProfiler_LOGIC2c()
	local tickRestCount = self.TickListRest.Count
	local tickRestElements = self.TickListRest.Elements
	for i=tickRestCount,1,-1 do
		tickRestElements[i]:Tick(delta)
	end

	if Lev._Timers and Lev._Timers.Count > 0 then
		Lev:TickTimers(delta)
	end
	local timerCount = self.TimerList.Count
	local timerElements = self.TimerList.Elements
	for i=timerCount,1,-1 do
		local v = timerElements[i]
		if v._Timers and v._Timers.Count > 0 then
			v:TickTimers(DELTA)
		else
			self.TimerList:FastRemove(v)
		end
	end

	self:DeleteKilled()
end
--============================================================================
function GObjects:Synchronize(delta)
	Lev:Synchronize()
	local count = self.SynchronizeList.Count
	local elements = self.SynchronizeList.Elements
	for i=count,1,-1 do
		elements[i]:Synchronize()
	end
end
--============================================================================
function GObjects:Render(delta)
	--Lev:Render()
	local count = self.RenderListWeapons.Count
	local elements = self.RenderListWeapons.Elements
	for i=count,1,-1 do
		elements[i]:Render(delta)
	end

	local count = self.RenderList.Count
	local elements = self.RenderList.Elements
	for i=count,1,-1 do
		elements[i]:Render(delta)
	end
end
--============================================================================
function GObjects:PostRender(delta)
	local count = self.PostRenderList.Count
	local elements = self.PostRenderList.Elements
	for i=count,1,-1 do
		elements[i]:PostRender(delta)
	end
end
--============================================================================
function GObjects:Tick2(delta)
	if Lev.Tick2 then Lev:Tick2(delta) end
	local count = self.Tick2List.Count
	local elements = self.Tick2List.Elements
	for i=count,1,-1 do
		elements[i]:Tick2(delta)
	end
end
--============================================================================
function GObjects:Tick3(delta)
	if Lev.Tick3 then Lev:Tick3(delta) end
	local count = self.Tick3List.Count
	local elements = self.Tick3List.Elements
	for i=count,1,-1 do
		elements[i]:Tick3(delta)
	end
end
--============================================================================
function GObjects:Clear()
	local count = self.Count
	local elements = self.Elements
	for i=count,1,-1 do
		local o = elements[i]
		if not o._ToKill and o.OnToKill then o:OnToKill() end
		if o.Delete then
			o:Delete()
		end
		_G[o._Name] = nil
	end

	if Lev then
		Lev:Delete()
		_G[Lev._Name] = nil
		Lev = nil
	end

	Array.Clear(self)
	setmetatable(self.Elements,{__mode="vk"})

	self.TickListActors:Clear()
	setmetatable(self.TickListActors.Elements,{__mode="vk"})
	self.TickListItems:Clear()
	setmetatable(self.TickListItems.Elements,{__mode="vk"})
	self.TickListRest:Clear()
	setmetatable(self.TickListRest.Elements,{__mode="vk"})

	self.RenderList:Clear()
	setmetatable(self.RenderList.Elements,{__mode="vk"})

	self.RenderListWeapons:Clear()
	setmetatable(self.RenderListWeapons.Elements,{__mode="vk"})

	self.RenderListQuads:Clear()
	setmetatable(self.RenderListQuads.Elements,{__mode="vk"})

	self.PostRenderList:Clear()
	setmetatable(self.PostRenderList.Elements,{__mode="vk"})

	self.Tick2List:Clear()
	setmetatable(self.Tick2List.Elements,{__mode="vk"})

	self.Tick3List:Clear()
	setmetatable(self.Tick3List.Elements,{__mode="vk"})

	self.UpdateListActors:Clear()
	setmetatable(self.UpdateListActors.Elements,{__mode="vk"})
	self.UpdateListItems:Clear()
	setmetatable(self.UpdateListItems.Elements,{__mode="vk"})
	self.UpdateListRest:Clear()
	setmetatable(self.UpdateListRest.Elements,{__mode="vk"})


	self.SynchronizeList:Clear()
	setmetatable(self.SynchronizeList.Elements,{__mode="vk"})

	self.TimerList:Clear()
	setmetatable(self.TimerList.Elements,{__mode="vk"})

	Actors:Clear() -- CActor
	setmetatable(Actors.Elements,{__mode="vk"})

	Actors.AliveList:Clear()
	setmetatable(Actors.AliveList.Elements,{__mode="vk"})

	self.CheckPoints:Clear()
	setmetatable(self.CheckPoints.Elements,{__mode="vk"})

	for i,v in self.ClassLists do
		v:Clear()
		setmetatable(v.Elements,{__mode="vk"})
	end

	self.PostRestoreList:Clear()
	setmetatable(self.PostRestoreList.Elements,{__mode="vk"})

	self.AfterLoadList:Clear()
	setmetatable(self.AfterLoadList.Elements,{__mode="vk"})

	self.ObjNames = {}
end
--============================================================================
function GObjects:Delete(obj)
	if not obj._ToKill and obj.OnToKill then obj:OnToKill() end
	if obj.Delete then
		obj:Delete()
	end
	self:FastRemove(obj)
	obj:RemoveFromTables()
	_G[obj._Name] = nil
end
--============================================================================
function GObjects:Clone(dstName,src)
	local obj = Clone(src)
	if obj.OnClone then obj:OnClone(src) end
	GObjects:Add(dstName,obj)
	return obj
end
--============================================================================
function GObjects:FindActorByModel(mdl)
	local count = self.Count
	local elements = self.Elements
	for i=1,count do
		local o = elements[i]
		if o._Entity and o._Entity == mdl then
			return o
		end
	end
	return nil
end
--============================================================================
function GObjects:FindByName(name)
	return _G[name]
end
--============================================================================
function GObjects:GetAllObjectsByClass(class)
	return self.ClassLists[class].Elements
end
--============================================================================
function GObjects:Rename(obj,newname)
	if not obj then return end

	local old = Clone(obj)

	local oldname = obj._Name
	getfenv()[newname] = obj
	obj._Name = newname
	getfenv()[oldname] = nil

	obj:Apply(old)
end
--============================================================================
function GObjects:SaveToCurrentLevel(obj)
	if not obj then return end
	local path = "../Data/Levels/"..Lev._Name.."/"

	if obj._MapEntity then
		path = path.."MapEntities/"
	elseif obj._Class ~= "CLevel" then
		path = path..obj._Class.."/"
		FS.CreateDirectory(path)
		path = path..obj._Name.."."..obj._Class
		obj:SaveObject(path)
		return
	end

	FS.CreateDirectory(path)
	if obj.SaveObject then
		obj:SaveObject(path..obj._Name.."."..obj._Class)
	else
		SaveObject(path..obj._Name.."."..obj._Class,obj)
	end
end
--============================================================================
function GObjects:Rescale(factor,class)
	if not class then
		Lev:Rescale(factor)
		local count = self.Count
		local elements = self.Elements
		for i=1,count do
			elements[i]:Rescale(factor)
		end
	else
		local tmp = self:GetAllObjectsByClass(class)
		for i,o in tmp do
			o:Rescale(factor)
		end
	end
end
--============================================================================
function GObjects:FlipZ(factor)
	Lev:FlipZ(factor)
	local count = self.Count
	local elements = self.Elements
	for i=1,count do
		elements[i]:FlipZ(factor)
	end
end
--============================================================================
function GObjects:ResetObject(obj)
	local name,class = obj._Name,obj._Class
	ENTITY.PO_Enable(obj._Entity,false)
	self:ToKill(obj)
	self:DeleteKilled()
	local o = LoadObj("../Data/Levels/"..Lev._Name.."/"..class.."/"..name.."."..class,true)
	GObjects:Add(name,o)
	o:Apply()
	if o.AfterLoad then o:AfterLoad() end
end
--============================================================================
function GObjects:Save(class)
	local path = "../Data/Levels/"..Lev._Name.."/"..class.."/"
	FS.CreateDirectory(path)
	if not class then
		local count = self.Count
		local elements = self.Elements
		for i=1,count do
			elements[i]:SaveObject(path..o._Name.."."..o._Class)
		end
	else
		local tmp = self:GetAllObjectsByClass(class)
		for i,o in tmp do
			o:SaveObject(path..o._Name.."."..o._Class)
		end
	end
end
--============================================================================
function empty()
end
--============================================================================
ToKillArray = {}
function GObjects:ToKill(obj,no_entity)
	if not obj then return end
	if obj._ToKill then return end
	if no_entity then
		obj._NoEntity = true
	else
		if Game.GMode == GModes.SingleGame then
			ENTITY.EnableCollisions(obj._Entity, false)
		end
	end
	obj._ToKill = true
	if obj.OnToKill then obj:OnToKill() end

	if obj.Actions then
		obj:LaunchAction(obj.Actions.OnKill)
	end

	obj:ReleaseTimers()

	obj.Tick = empty
	obj.Update = empty
	obj.Synchronize = empty
	obj.Render = empty
	obj.PostRender = empty
	obj.Tick2 = empty
	obj.Tick3 = empty

	table.insert(ToKillArray,obj)
end
--============================================================================
function GObjects:DeleteKilled()
	local array = TableClone(ToKillArray)
	ToKillArray = {}
	for i,v in array do
		if EntityToObject[v._Entity] then
			EntityToObject[v._Entity] = nil
		end
		if v._NoEntity then v._Entity = 0 end
		GObjects:Delete(v)
	end
end
--============================================================================
--[[function GObjects:RefreshFromTemplates()
	-- trzeba stworzyc obiekt z templata i zaladowac go z pliku
	-- po prostu LoadObj

	local count = self.Count
	local elements = self.Elements
	for i=1,count do
		local o = elements[i]
		if o.Template and string.len(o.Template) > 2 then
			local old = Clone(o)
			Inherit(o,LoadTemplate(o.Template),true)
			o:Apply(old)
			old = nil
		else
			o.Template = nil
		end
	end
end]]
--============================================================================