Cache = {
	CachedTextures = {}
}

CacheLog = false
--============================================================================
function Cache:PrecacheParticleFX(fx)
	if not fx then return end
	if Cached[fx] then return end
	Cached[fx] = true
	if CacheLog then Game:Print("CACHE PFX: "..fx) end
	local e = ENTITY.Create(ETypes.ParticleFX,"cache",fx)
	LoadParticleFX(e,fx)
	ENTITY.Release(e)
end
--============================================================================
function Cache:PrecacheDecal(decal)
	if Cached[decal] then return end
	Cached[decal] = true
	if CacheLog then Game:Print("CACHE DECAL: "..decal) end
	local e = ENTITY.Create(ETypes.Decal,decal,"cache")
	ENTITY.Release(e)
	--		Decal* decal = (Decal*)GEngine->World->CreateEntity(Entity::ETypeDecal,L.GetString(2),"",L.GetFloat(9,1.0f));
end
--============================================================================
function Cache:PrecacheTrail(trail)
	if Cached[trail] then return end
	Cached[trail] = true
	if CacheLog then Game:Print("CACHE TRAIL: "..trail) end
	local e = ENTITY.Create(ETypes.Trail,trail,"cache")
	ENTITY.Release(e)
end
--============================================================================
function Cache:PrecacheTexture(texture)
	if Cached[texture] then return end
	Cached[texture] = true
	if CacheLog then Game:Print("CACHE TEXTURE: "..texture) end
	self.CachedTextures[texture] = MATERIAL.Create(texture)
end
--============================================================================
function Cache:PrecacheBillboard(objname)
	local obj = FindObj(objname)
	if not obj then return end
	self:PrecacheTexture("Particles/"..obj.Texture)
end
--============================================================================
function Cache:PrecacheActor(objname,scale)
	if Cached[objname] then return end

	local obj = FindObj(objname)
	if not obj then return end
	if not scale then
		scale = obj.Scale
	else
		scale = scale * obj.Scale
	end

	if not obj.Model then
		return
	end

	Cached[objname] = true

	local hash = obj.Model .. scale
	if not Cached[hash] then
		Cached[hash] = true

		--MsgBox("precache actor "..objname)
		--Game:Print("---------------------------------------------------------------------")
		--Log("CACHE MDL: "..hash.."\n")
		if CacheLog then Game:Print("CACHE MDL: "..hash) end
		local mdl = ENTITY.Create(ETypes.Model,obj.Model,"cache",scale*0.1)
		local anims = FS.FindFiles("../Data/Models/"..obj.Model..".*.ani",1,0)
		local n = table.getn(anims)
		for i=1,n do
			local i1 = string.find(anims[i],'.',1,true)
			local i2 = string.find(anims[i],'.',i1+1,true)
			if i2 then
				anims[i] = string.sub(anims[i],i1+1,i2-1)
				local  loop = false
				if string.find(anims[i],"idle") or string.find(anims[i],"walk") or string.find(anims[i],"run") then
					loop = true
				end
				local anm = MDL.LoadAnim(mdl,anims[i],loop)
				if CacheLog then
					if loop then
						--Log("  "..anims[i]..":"..anm..":looped\n")
						Game:Print("  "..anims[i]..":"..anm..":looped")
					else
						--Log("  "..anims[i]..":"..anm..":normal\n")
						Game:Print("  "..anims[i]..":"..anm..":normal")
					end
				end
			end
		end

		if obj.deathExplosionItem then
			ENTITY.PO_Create(mdl,BodyTypes.Fatter,-1)
			ENTITY.ExplodeItem(mdl, "../Data/Items/"..obj.deathExplosionItem, 0, 0, 0, obj.deathExplosionItemScale)
		end

		-- weapons specular/normal
		if obj.ReloadTextures then
			local o = Clone(obj)
			o._Entity = mdl
			o:ReloadTextures()
		end

		ENTITY.Release(mdl)

		-- gib
		if obj.enableGibWhenHPBelow and obj.Model ~= "bones" and (not IsGermanBuild() or obj.Model== "tank" or obj.Model == "tank_FA" or obj.Model == "tiger" or obj.Model == "t34") then
			if CacheLog then Game:Print("CACHE GIB: "..obj.Model.."_gib") end
			local mdl = ENTITY.Create(ETypes.Model,obj.Model.."_gib","cache",scale*0.1)
			ENTITY.Release(mdl)
		end
	end

	if obj.AiParams then
		-- Throwable Items
		if obj.AiParams.ThrowableItem and obj.AiParams.ThrowableItem ~= "" then
			--MsgBox(obj.AiParams.ThrowableItem)
			self:PrecacheItem(obj.AiParams.ThrowableItem)
		end

		if obj.AiParams.NextThrowableItem and obj.AiParams.NextThrowableItem ~= "" then
			--MsgBox(obj.AiParams.NextThrowableItem)
			self:PrecacheItem(obj.AiParams.NextThrowableItem)
		end

		if obj.AiParams.weapon then
			if obj.AiParams.weapon.fireParticle then
				self:PrecacheParticleFX(obj.AiParams.weapon.fireParticle)
			end
			if obj.AiParams.weapon.bulletHitWallParticle then
				self:PrecacheParticleFX(obj.AiParams.weapon.bulletHitWallParticle)
			end
		end
	end

	if obj.s_SubClass then
		-- Particles Definitions
		if obj.s_SubClass.ParticlesDefinitions then
			for i,o in obj.s_SubClass.ParticlesDefinitions do
				if o.pfx then self:PrecacheParticleFX(o.pfx) end
			end
		end

		-- binded FX
		if obj.s_SubClass.bindFX then
			if type(obj.s_SubClass.bindFX[1]) == "table" then
				for i,o in obj.s_SubClass.bindFX do
					self:PrecacheParticleFX(o[1])
				end
			else
				self:PrecacheParticleFX(obj.s_SubClass.bindFX[1])
			end
		end

		-- trails
		if obj.s_SubClass.Trails then
			for i,o in obj.s_SubClass.Trails do
				self:PrecacheTrail(o.name)
			end
		end

		-- billboards
		if obj.s_SubClass.BillBoard then
			self:PrecacheBillboard(obj.s_SubClass.BillBoard.template)
		end

		if obj.s_SubClass.xchgTextures then
			for i,v in obj.s_SubClass.xchgTextures do
				local tex = v[2]
				if not self.CachedTextures[tex] then
					self.CachedTextures[tex] = MATERIAL.Create("models/"..obj.Model.."/"..tex)
				end
				if obj.enableGibWhenHPBelow then
					local texgib = v[2].." gib"
					if not self.CachedTextures[texgib] then
						self.CachedTextures[texgib] = MATERIAL.Create("models/"..obj.Model.."_gib/"..tex)
					end
				end
			end
		end

		-- sounds definitions
		self:PrecacheSoundsDef(obj)
	end

	if obj.OnPrecache then obj:OnPrecache() end
end
--============================================================================
function Cache:PrecacheSpawnPoint(objname)
	local obj = FindObj(objname)
	if not obj then return end
	if Templates[obj.SpawnTemplate] then
		if Templates[obj.SpawnTemplate]._Class == "CItem" then
			self:PrecacheItem(obj.SpawnTemplate)
		else
			self:PrecacheActor(obj.SpawnTemplate)
		end
	end
	if not Cached[obj.SpawnFX] then
		-- preload
		Cached[obj.SpawnFX] = true
		local temp = Templates[obj.SpawnFX]
		if temp.OnPrecache then temp.OnPrecache() end
	end
end
--============================================================================
--function Cache:PrecacheMesh(pack,mesh,scale,centered)
--	local item = ENTITY.Create(ETypes.Mesh,"../Data/Items/"..pack,mesh,scale,centered)
--	ENTITY.Release(item)
--end
--============================================================================
function Cache:PrecacheItem(objname)
	local obj = Clone(FindObj(objname))
	if not obj then return end
	if obj.PreApply then obj:PreApply() end

	if obj.Model and obj.Model ~= "" then
		self:PrecacheActor(objname)
		return
	end

	local hash = obj.Pack .. obj.Mesh .. obj.Scale
	if not Cached[hash] then
		Cached[hash] = true

		if CacheLog then Game:Print("CACHE MESH: "..hash) end
		if fLog then
			fLog:write(obj.Pack..","..obj.Mesh..","..obj.Scale.."\n")
		end

		local item = ENTITY.Create(ETypes.Mesh,"../Data/Items/"..obj.Pack,obj.Mesh,obj.Scale,not obj.DontTranslateToZero)
		if obj.s_SubClass then
			if obj.s_SubClass.bindFX then
				if type(obj.s_SubClass.bindFX[1]) == "table" then
					for i,o in obj.s_SubClass.bindFX do
						self:PrecacheParticleFX(o[1])
					end
				else
					self:PrecacheParticleFX(obj.s_SubClass.bindFX[1])
				end
			end
			if obj.s_SubClass.BillBoard then
				self:PrecacheBillboard(obj.s_SubClass.BillBoard.template)
			end
		end

		-- destroy pack
		if obj.DestroyPack then
			if CacheLog then Game:Print("CACHE DESTROY PACK: "..obj.DestroyPack) end
			ENTITY.PO_Create(item,BodyTypes.FromMesh,obj.Scale,nil,true)
			ENTITY.ExplodeItem(item, "../Data/Items/"..obj.DestroyPack, 0, 0, 0)
			if obj.Destroy.Effect then
				self:PrecacheParticleFX(obj.Destroy.Effect)
			end
			if obj.Destroy.ThrowItem then
				for i,o in obj.Destroy.ThrowItem do
					self:PrecacheItem(o)
				end
			end
		end
		ENTITY.Release(item)
	end

	-- inny template moze wykorzystywac tego samego mesha
	if obj.BaseObj ~= "NoName.CItem" and Templates[obj.BaseObj] then
		hash = hash..obj.BaseObj
		if Cached[hash] and obj.OnPracache == Templates[obj.BaseObj].OnPracache then return end
		Cached[hash] = true
	end
	-- binded FX - treasueres
	if obj.FX then
		local xx = {obj.FX}
		if type(obj.FX[1]) == "table" then xx = obj.FX end
		for i,v in xx do
			self:PrecacheParticleFX(v[1])
		end
	end

	-- sounds definitions
	self:PrecacheSoundsDef(obj)
	if obj.SoundsImpact then self:PrecacheSounds(obj.SoundsImpact) end
	if obj.CollisionSound then self:PrecacheSounds(obj.CollisionSound) end
	if obj.LoopSound then self:PrecacheSounds(obj.LoopSound) end
	if obj.ThrowSound then self:PrecacheSounds(obj.ThrowSound)  end

	if obj.OnPrecache then obj:OnPrecache() end
end
--============================================================================
function Cache:PrecacheSounds(sounds,path)
	if not sounds then return end
	local xx = {sounds}
	if type(sounds) == "table" then xx = sounds end
	for i,v in xx do
		local s = v
		local snd
		if string.find(s,"$/") then
			s = string.gsub(s,"$/","")
			snd =  "../Data/Sounds/"..s..".wav"
		else
			if path then
				snd = "../Data/Sounds/"..path..s..".wav"
			else
				snd = "../Data/Sounds/"..s..".wav"
			end
		end
		snd = string.lower(snd)
		if Cached[snd] then return end
		Cached[snd] = true
		if CacheLog then Game:Print("CACHE SOUND: "..snd) end
		SOUND.PreloadFile(snd)
	end
end
--============================================================================
function Cache:PrecacheSoundsDef(obj)
	-- Sounds Definitions
	if obj.s_SubClass and obj.s_SubClass.SoundsDefinitions then
		local s = obj.s_SubClass.SoundsDefinitions
		for i,o in s do
			if type(o) == "table" then
				local path = o.path or s.path
				if not path and obj._SoundDirectory then
					path = "actor/"..obj.Model.."/"
					if obj.s_SubClass.SoundDir then
						path = "actor/"..obj.s_SubClass.SoundDir.."/"
					end
				end
				self:PrecacheSounds(o.samples,path)
			end
		end
	end
end
--============================================================================
function Cache:PrecacheMPModel(model)
	local mdl = ENTITY.Create(ETypes.Model,model,"cache",0.155)
	ENTITY.Release(mdl)
	if not IsGermanBuild() then
		local mdl = ENTITY.Create(ETypes.Model,model.."_gib","cache",0.155)
		ENTITY.Release(mdl)
	end
end
--============================================================================
function Cache:PrecacheLevel(name)

	local MATERIAL = MATERIAL
	local PMENU = PMENU

	Cached = {}
	if self.CachedTextures then
		for i,t in self.CachedTextures do
			MATERIAL.Release(t)
		end
		self.CachedTextures = {}
	end

	local count = GObjects.Count
	local elements = GObjects.Elements

	local overall = PMENU.GetLoadingScreenOverall() + count + 8
	if Game.PlayerEnabledWeapons then overall = overall + table.getn(Game.PlayerEnabledWeapons) end
	PMENU.SetLoadingScreenOverall( overall, 20 )
	for i=1,count do
		local o = elements[i]
		if o._Class == "CItem" then self:PrecacheItem(o._Name)
		elseif o._Class == "CParticleFX" then self:PrecacheParticleFX(o.Effect)
		elseif o._Class == "CSound"	then self:PrecacheSounds(Text2Tab(o.Sound,';')[1])
		elseif o._Class == "CSpawnPoint" then self:PrecacheSpawnPoint(o._Name)
		elseif o._Class == "CActor"	then self:PrecacheActor(o._Name)
		elseif o.OnPrecache then o:OnPrecache()
		end
		PMENU.LoadingProgress()
	end

	if Lev.OnPrecache then Lev:OnPrecache() end

	if Game.GMode ~= GModes.SingleGame then

		self:PrecacheActor("RazorCube.CWeapon")
		self:PrecacheActor("Bonegun.CWeapon")
		self:PrecacheActor("CannonGun.CWeapon")
		self:PrecacheActor("MagicCrossbow.CWeapon")
		self:PrecacheActor("Screamer.CWeapon")
		self:PrecacheActor("HellBlade.CWeapon")
		self:PrecacheActor("Ectoplasmer.CWeapon")
		self:PrecacheActor("EggBomb.CWeapon")

		if MPCfg.GameMode ~= "" then Game:BrightSkin(entity, true) end
		self:PrecacheMPModel("mp-model-demon")
		self:PrecacheMPModel("mp-model-fallenangel")
		self:PrecacheMPModel("mp-model-knight")
		self:PrecacheMPModel("mp-model-beast")
		self:PrecacheMPModel("mp-model-painkiller")
		self:PrecacheMPModel("mp-model-player6")
		self:PrecacheMPModel("mp-model-player7")
		self:PrecacheMPModel("mp-model-belial")
		self:PrecacheActor("FX_ItemRespawn.CActor")
		self:PrecacheItem("SoulMP.CItem")

		self:PrecacheSoundsDef(CPlayer)
	else

--		if Game.GHero == GModes.Belial then
			self:PrecacheActor("RazorCube.CWeapon")
			self:PrecacheActor("Bonegun.CWeapon")
			self:PrecacheActor("CannonGun.CWeapon")
			self:PrecacheActor("MagicCrossbow.CWeapon")
			self:PrecacheActor("Screamer.CWeapon")
			self:PrecacheActor("HellBlade.CWeapon")
			self:PrecacheActor("Ectoplasmer.CWeapon")
			self:PrecacheActor("EggBomb.CWeapon")
--[[	else
			self:PrecacheActor("PainKiller.CWeapon")
			self:PrecacheActor("Shotgun.CWeapon")
			self:PrecacheActor("StakeGunGL.CWeapon")
			self:PrecacheActor("MiniGunRL.CWeapon")
			self:PrecacheActor("DriverElectro.CWeapon")
			self:PrecacheActor("RifleFlameThrower.CWeapon")
			self:PrecacheActor("BoltGunHeater.CWeapon")
		end]]

		-- treasures
		self:PrecacheItem("CoinG.CItem")
		self:PrecacheItem("CoinS.CItem")

		PMENU.LoadingProgress()

		self:PrecacheItem("RingB.CItem")
		self:PrecacheItem("RingR.CItem")
		self:PrecacheItem("StoneB.CItem")
		self:PrecacheItem("StoneG.CItem")
		self:PrecacheItem("StoneR.CItem")

		PMENU.LoadingProgress()

		self:PrecacheItem("Energy.CItem")
	end

	PMENU.LoadingProgress()

	MATERIAL.Create("items/1")
	MATERIAL.Create("items/2")
	MATERIAL.Create("items/3")
--	MATERIAL.Create("special/flashlight")
	MATERIAL.Create("special/warp_dudv",4)
	self:PrecacheDecal("shadow")
	self:PrecacheTrail("trail_sword")

	PMENU.LoadingProgress()

	self:PrecacheItem("Blood.CItem")
	self:PrecacheActor("FX_splash.CActor")
	self:PrecacheActor("FX_splash.CActor",1.5)
--  self:PrecacheDecal("splash_big")
	self:PrecacheDecal("bloodLeak")

	PMENU.LoadingProgress()

	self:PrecacheParticleFX("gibExplosion")
	self:PrecacheParticleFX("FX_gib_blood")
	self:PrecacheParticleFX("but")
	self:PrecacheParticleFX("butk")
	self:PrecacheParticleFX("butbig")
	self:PrecacheParticleFX("demonflame")
	self:PrecacheParticleFX("BodyBlood")
	self:PrecacheParticleFX("BodyExplosion")
	self:PrecacheParticleFX("elektrodeath")
	self:PrecacheParticleFX("RifleHitWall")
	self:PrecacheParticleFX("FX_BrokenGlass")
	self:PrecacheParticleFX("barrel_flame_FX")
	self:PrecacheParticleFX("barrel_part_FX")
	self:PrecacheParticleFX("energy")

	PMENU.LoadingProgress()

	self:PrecacheSounds({"misc/weapon-hide","misc/weapon-show"})
	self:PrecacheSounds({"impacts/gib_frozen1","impacts/gib_frozen2","impacts/gib_frozen3"})
	self:PrecacheSounds({"impacts/gib_big","impacts/gib_big2","impacts/gib_big3"})

	local temp
	-- precache processes
--	temp = Templates["FlashScreen.CProcess"]
	temp = Templates["DemonFX.CProcess"]
	temp = Templates["DemonFXWarp.CProcess"]
	temp = Templates["EndLevel.CProcess"]
	temp = Templates["PMusicFade.CProcess"]
	temp = Templates["PFadeInOutLight.CProcess"]
	temp = Templates["TStomp.CProcess"]
	temp = Templates["TWait.CProcess"]
	PMENU.LoadingProgress()

	Cached = nil

	PMENU.LoadingProgress()

	if CacheLog then
		io.close(fLog)
	end
end
--============================================================================