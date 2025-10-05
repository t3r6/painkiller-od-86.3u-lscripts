--============================================================================
function Ectoplasmer:OnReleaseEntity()
	self:OnChangeWeapon()
	if self._sndLoop then
		SOUND2D.Delete(self._sndLoop)
		self._sndLoop = nil
	end
	if self._sndLoop2 then
		SOUND2D.Delete(self._sndLoop2)
		self._sndLoop2 = nil
	end
end
--============================================================================
function Ectoplasmer:OnCreateEntity(entity)
	self._sndLoop = SOUND2D.Create(self:GetSndInfo("flame_loop",true))
	self._sndLoop2 = SOUND2D.Create(self:GetSndInfo("servo_loop",true))
	self:ReloadTextures()
end
--============================================================================
function Ectoplasmer:OnPrecache()
	CloneTemplate("Ectoplasmer.CWeapon"):LoadHUDData()
	Cache:PrecacheParticleFX("Ectoplasmer_UglyGreen")
	Cache:PrecacheParticleFX("Ectoplasmer_flame")
	Cache:PrecacheParticleFX("Ectoplasmer_Warp")
	Cache:PrecacheParticleFX("Ectoplasmer_plop")
	Cache:PrecacheParticleFX("Ectoplasmer_cloud")
	Cache:PrecacheParticleFX("ecto_sparks")
	Cache:PrecacheItem("GreenGoo.CItem")
	Cache:PrecacheItem("Ectoplasm.CItem")
end
--============================================================================
function Ectoplasmer:MuzzleFlashFX()
	-- protection for multiply lights simultaneously
	if not self._LightName or getfenv()[self._LightName] == nil then
		local x,y,z = ENTITY.PO_GetPawnHeadPos(self.ObjOwner._Entity)
		local fv = self.ObjOwner.ForwardVector
		local a = AddAction({{"Light:a[1],a[2],a[3],200,200,150, 5, 8 , 1, 0,0.05,0.05"}},nil,nil,x+fv.X*1.5,y+1.5,z+fv.Z*1.5)
		self._LightName = a._Name
		self:MuzzleFlash("ep_root_joint",0,0,0,0.5,"particles/rm",FRand(0,6.28))
	end
end
--============================================================================
function Ectoplasmer:EnableFX(mode)
	if self._oldmode == mode then return end

	--ENTITY.Release(self._light)
--	ENTITY.Release(self._fxStart)
	PARTICLE.Die(self._fxEnd)
	PARTICLE.Die(self._fxEnd2)
	PARTICLE.Die(self._fxEnd3)
	PARTICLE.Die(self._part1x)
	PARTICLE.Die(self._part2x)
	self._part1x = nil
	self._part2x = nil
	self._fxEnd = nil
	self._fxEnd2 = nil
	self._fxEnd3 = nil

	if mode == 1 then -- normal
		self._part1x=BindFX(self._Entity,"Ectoplasmer_UglyGreen",0.35,"ep_forcer_joint",0.55,0.15,0)
		self._part2x=BindFX(self._Entity,"Ectoplasmer_UglyGreen",0.35,"ep_forcer_joint",0.35,0.18,0)

		ENTITY.EnableGunPass(self._fxStart,true)
	end

	if mode == 2 then -- attack
		self._light = CreateLight(0,0,0,255,255,255,2,5,1)
		local scale = 1
		if self.ObjOwner.HasWeaponModifier then scale = 1.25 end
		self._fxEnd = BindFX(self._Entity,"Ectoplasmer_flame",0.4*scale,"ep_forcer_joint",0.65,0.15,-0.5,nil,nil,nil,0,1.57,0)
		self._fxEnd2 = BindFX(self._Entity,"Ectoplasmer_Warp",0.25*scale,"ep_root_joint",0,-4,1,nil,nil,nil,0,1.57,0)
		self._fxEnd3 = BindFX(self._Entity,"Ectoplasmer_plop",1.5*scale,"ep_root_joint",0,0.1,1,nil,nil,nil,0,1.57,0)
	end

	self._oldmode = mode
end
--============================================================================
function Ectoplasmer:OnChangeWeapon()
	SOUND2D.Stop(self._sndLoop)
	SOUND2D.Stop(self._sndLoop2)
	self:EnableFX(0)
end
--============================================================================
function Ectoplasmer:ReloadTextures()
	if not self._Entity then return end
	if Cfg.WeaponNormalMap == true then
		if Cfg.WeaponSpecular == false then
			MATERIAL.Replace("models/ectoplasmer","models/ectoplasmer_pb_no_specular")
		else
			MATERIAL.Replace("models/ectoplasmer","models/ectoplasmer_pb")
		end
	end
	MDL.EnableNormalMaps(self._Entity,Cfg.WeaponNormalMap)
end
--============================================================================
function Ectoplasmer:LoadHUDData()
	self._matAmmoIcon = MATERIAL.Create("HUD/Mw_hud/i_GreenGoo", TextureFlags.NoLOD)
	self._matEctoplasmIcon = MATERIAL.Create("HUD/Mw_hud/i_Ectoplasm", TextureFlags.NoLOD)
end
--============================================================================
function Ectoplasmer:DrawHUD(delta)
	local Hud = Hud
	local Cfg = Cfg

	local w,h = SCREEN_WIDTH,SCREEN_HEIGHT
	local sizex, sizey = MATERIAL.Size(Hud._matHUDRight)
	local hudsize = Cfg.HUDSize

	local ratiow = w/1024
	local ratioh = h/768

	local sub = string.sub
	local format = string.format

	local posx = (1024-118*hudsize)*w/1024
	local y = 768-hudsize*sizey
	if not (INP.IsFireSwitched() ~= (Game.SwitchFire[7] ~= Cfg.SwitchFire[7])) then
		Hud:Quad(self._matEctoplasmIcon,(1024-52*hudsize)*ratiow,(y+hudsize*13)*ratioh,hudsize,false)
		Hud:DrawDigitsText(posx,(y+hudsize*16)*ratioh,sub(format("%04d",Player.Ammo.Ectoplasm),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.Ectoplasm)
		if Game.GMode == GModes.SingleGame then
			Hud:Quad(self._matAmmoIcon,(1024-56*hudsize)*ratiow,(y+hudsize*49)*ratioh,hudsize,false)
			Hud:DrawDigitsText(posx,(y+hudsize*50)*ratioh,sub(format("%04d",Player.Ammo.GreenGoo),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.GreenGoo)
		end
	else
		if Game.GMode == GModes.SingleGame then
			Hud:Quad(self._matAmmoIcon,(1024-56*hudsize)*ratiow,(y+hudsize*12)*ratioh,hudsize,false)
			Hud:DrawDigitsText(posx,(y+hudsize*16)*ratioh,sub(format("%04d",Player.Ammo.GreenGoo),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.GreenGoo)
		end
		Hud:Quad(self._matEctoplasmIcon,(1024-52*hudsize)*ratiow,(y+hudsize*47)*ratioh,hudsize,false)
		Hud:DrawDigitsText(posx,(y+hudsize*50)*ratioh,sub(format("%04d",Player.Ammo.Ectoplasm),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.Ectoplasm)
	end
end
--============================================================================
function Ectoplasmer:Fire()
	local s = self:GetSubClass()
	if self.ObjOwner.Ammo.Ectoplasm > 0 then

		-- create rocket object
		local obj = GObjects:Add(TempObjName(),CloneTemplate("Ectoplasm.CItem"))
		local x,y,z = ENTITY.PO_GetPawnHeadPos(self.ObjOwner._Entity)
		local fv = self.ObjOwner.ForwardVector
		y = y - 0.2

		obj._lastTraceStartPoint = Vector:New(x,y,z)
		obj.Pos:Set(x+fv.X*1,y+fv.Y*1,z+fv.Z*1)
		obj.Rot:FromNormalZ(fv.X,fv.Y,fv.Z)
		obj.ObjOwner = self.ObjOwner
		obj:Apply()
		obj.Damage = s.BallDamage
		if self.ObjOwner.HasQuad then
			obj.Damage = math.floor(obj.Damage * 4)
		end
		local speed = s.BallSpeed
		if self.ObjOwner.HasWeaponModifier then speed = speed * 1.6 end
		ENTITY.SetVelocity(obj._Entity,fv.X*speed,fv.Y*speed,fv.Z*speed)
		ENTITY.PO_EnableGravity(obj._Entity,false)
		ENTITY.EnableDraw(obj._Entity, false, false)

		PlayLogicSound("FIRE",self.ObjOwner.Pos.X,self.ObjOwner.Pos.Y,self.ObjOwner.Pos.Z,12,24,self.ObjOwner)
		BindFX(self._Entity,"Ectoplasmer_cloud", 1, "ep_forcer_joint",0.45,0.15,0)
		BindFX(self._Entity,"ecto_sparks",0.5,"ep_forcer_joint",-0.5,-0.05,-0.1)
		self.FireSFX(self.ObjOwner._Entity, self.ObjOwner.Ammo.Ectoplasm)
	else
		self.OutOfAmmoFX(self.ObjOwner._Entity,1)
		self.ShotTimeOut = s.FireTimeout * 5
		self._ActionState = "Idle"
		self._fire = false
	end
end
--============================================================================
function Ectoplasmer:OnFinishFire(oldstate)
	self.OnReloadFX(self.ObjOwner.ClientID,self.ObjOwner._Entity, self.ObjOwner.Ammo.Ectoplasm)
end
--============================================================================
function Ectoplasmer:OnReloadFX(pe,ammo)
	local t = Templates["Ectoplasmer.CWeapon"]
	local s = t:GetSubClass()
	local player = EntityToObject[pe]
	if player then
		player.Ammo.Ectoplasm = ammo
		local cw = player:GetCurWeapon()
		cw.ShotTimeOut = 0
		cw._ShotInterval = 0
		cw._ActionState = "Idle"
		cw._fire = false
		if player == Player then
		--	cw:SetAnim("attack2",false)
		end
		--t:SndEnt("rifle_reload",pe)
	end
end
Network:RegisterMethod("Ectoplasmer.OnReloadFX", NCallOn.ServerAndSingleClient, NMode.Reliable, "eu")
--============================================================================
-- ALT FIRE -
--============================================================================
function Ectoplasmer:AltFire()

	if Game.GMode ~= GModes.SingleGame then
		self._ActionState = "Idle"
		self._altfire = false
		return
	end

	if self.ObjOwner.Ammo.GreenGoo > 0 then
		self.StartAltFireFX(self.ObjOwner._Entity, self.ObjOwner.Ammo.GreenGoo)
	else
		local s = self:GetSubClass()
		self.OutOfAmmoFX(self.ObjOwner._Entity,2)
		self.ShotTimeOut = s.AltFireTimeout * 4
		self._ShotInterval = 0
		-- to jakos inaczej rozwiazac, zeby outofammo od razu ustawialo idle'a
		self._ActionState = "Idle"
		self._altfire = false
	end
end
--============================================================================
function Ectoplasmer:OnFinishAltFire()
	self.FinishAltFireFX(self.ObjOwner.ClientID, self.ObjOwner._Entity,self.ObjOwner.Ammo.GreenGoo)
end
--============================================================================
function Ectoplasmer:StartAltFireFX(pe,ammo)
	local player = EntityToObject[pe]
	local t = Templates["Ectoplasmer.CWeapon"]
	local s = t:GetSubClass()

	if player then
		local cw = player:GetCurWeapon()
		local x,y,z = ENTITY.PO_GetPawnHeadPos(player._Entity)
		local fv = player.ForwardVector
		player.Ammo.GreenGoo = ammo
		cw.ShotTimeOut = s.AltFireTimeout

		if player == Player then
			SOUND2D.SetLoopCount(cw._sndLoop,0)
			SOUND2D.Play(cw._sndLoop)
			SOUND2D.SetLoopCount(cw._sndLoop2,0)
			SOUND2D.Play(cw._sndLoop2)
			cw:ForceAnim("attack2_start",false)
			cw._ActionState = "AltFire"
			cw:EnableFX(2)
		end
	end
	QuadSound(pe)
	t:SndEnt("flame_start",pe)
end
Network:RegisterMethod("Ectoplasmer.StartAltFireFX", NCallOn.ServerAndAllClients, NMode.Reliable, "eu")
--============================================================================
function Ectoplasmer:FinishAltFireFX(pe,ammo)
	local player = EntityToObject[pe]
	if not player then return end

	player.Ammo.GreenGoo = ammo
	local cw = player:GetCurWeapon()
	cw._ActionState = "FinishFire"
	cw._altfire = false
	if player == Player then
		cw:EnableFX(1)
		cw:SetAnim("attack2_stop",false)
		cw:Snd2D("flame_stop",pe)
		SOUND2D.Stop(cw._sndLoop)
		SOUND2D.Stop(cw._sndLoop2)
	end
end
Network:RegisterMethod("Ectoplasmer.FinishAltFireFX", NCallOn.ServerAndSingleClient, NMode.Reliable, "eu")

--============================================================================
function Ectoplasmer:OnFinishAnim(anim)
	if anim == "attack2_stop" then
		self._ActionState = "Idle"
	end
	if anim == "attack2_start" then
		self:SetAnim("attack2_prostredek",true)
	end
end
--============================================================================
function Ectoplasmer:OnUpdate() -- COMMON: CLIENT & SERVER
	local s = Templates["Ectoplasmer.CWeapon"]:GetSubClass()

	if self._ActionState == "Fire" then
		if self.ObjOwner.Ammo.Ectoplasm > 0 then
			self._ShotInterval = self._ShotInterval - 1
			if self._ShotInterval <= 0 then
				PlayLogicSound("FIRE",self.ObjOwner.Pos.X,self.ObjOwner.Pos.Y,self.ObjOwner.Pos.Z,12,26,self.ObjOwner)
				if Game.GMode ~= GModes.MultiplayerClient then
					self.OnReloadFX(self.ObjOwner.ClientID,self.ObjOwner._Entity,self.ObjOwner.Ammo.Ectoplasm)
				end
			end
		end

		self.ObjOwner.State = 71
		return
	else
		self.ObjOwner.State = 7
	end

	if self._ActionState == "AltFire" and self.ObjOwner.Ammo.GreenGoo > 0 then
		if self.ObjOwner._jammed then
			self:OnFinishAltFire()
			self._altfire = false
			return
		end

		if not Game.NoAmmoLoss then self.ObjOwner.Ammo.GreenGoo = self.ObjOwner.Ammo.GreenGoo - 1 end
		self._ShotInterval = s.AltFireTimeout
		if self.ObjOwner.Ammo.GreenGoo <= 0 then
			self.ObjOwner.Ammo.GreenGoo = 0
			self:OnFinishAltFire()
		else
			if self.Animation ~= "attack2_start" then
				self:SetAnim("attack2_prostredek",true)
			end
			self:FlameThrowerTest()
		end
	else
		self:EnableFX(1)
	end
end
--============================================================================
function Ectoplasmer:FlameThrowerTest()
	local s = Templates["Ectoplasmer.CWeapon"]:GetSubClass()
	-- havok's trace from player

	local fv = self.ObjOwner.ForwardVector
	local cx,cy,cz = ENTITY.PO_GetPawnHeadPos(self.ObjOwner._Entity)
	local rot = Quaternion:New_FromNormalZ(fv.X,fv.Y,fv.Z)
	local b,d,tx,ty,tz,nx,ny,nz,he,e
	local scale = 1
	if self.ObjOwner.HasWeaponModifier then scale = 1.25 end
	for i,o in s.FlameRangePoints do
		local sx,sy,sz = rot:TransformVector(o[1]*scale,o[2]*scale,o[3]*scale)
		b,d,tx,ty,tz,nx,ny,nz,he,e = self.ObjOwner:TraceToPoint(cx+sx,cy+sy,cz+sz)
		if b then break end
	end
	if b and e then
		local obj = EntityToObject[e] -- LUA gameobject
		if obj then
			if obj.OnDamage then obj:OnDamage(s.FlameDamage,self.ObjOwner,AttackTypes.GreenGoo,tx,ty,tz,nx,ny,nz,he) end
			if obj._Class == "CActor" and not obj.IsBoss then
				obj:SlowObject(obj,0.33)
				local tdj = obj.s_SubClass.DeathJoints
				if not obj._SlowedDown then
					if tdj then
						for i=1,table.getn(tdj) do
							obj:BindFX("Ectoplasmer_acidsmoke", 0.3, tdj[i])
						end
					else
						obj:BindFX("Ectoplasmer_acidsmoke", 0.2, "root")
					end
					obj._SlowedDown = true
				end
			end
		end
	end
end
--============================================================================
-- NET EVENTS
--============================================================================
--============================================================================
-- COMMON: CLIENT & SERVER
function Ectoplasmer:FireSFX(pe,ammo)
	local player = EntityToObject[pe]

	local t = Templates["Ectoplasmer.CWeapon"]
	-- update ammo on proper client and server
	if player then
		local s = t:GetSubClass()
		local x,y,z = ENTITY.GetPosition(pe)
		if not Game.NoAmmoLoss then ammo = ammo - 1 end
		if ammo < 0 then ammo = 0 end
		player.Ammo.Ectoplasm = ammo
		local cw = player:GetCurWeapon()
		cw.ShotTimeOut = s.FireTimeout
		cw._ShotInterval = s.FireTimeout + s.ReloadTimeout
		cw._ActionState = "Fire"
		cw:ForceAnim("attack1",false)
		cw:MuzzleFlashFX()
		Game._EarthQuakeProc:Add(x,y,z, 2, 4, 0.1, 0.1, false)
	end
	QuadSound(pe)

	t:SndEnt("rifle_shot",pe)
	t:SndEnt("rifle_shot2",pe)
	t:SndEnt("rifle_shell",pe)
end
Network:RegisterMethod("Ectoplasmer.FireSFX", NCallOn.ServerAndAllClients, NMode.Reliable, "eu")
--============================================================================
function Ectoplasmer:OutOfAmmoFX(entity,fire)
	Templates["Ectoplasmer.CWeapon"]:SndEnt("out_of_ammo",entity)
end
Network:RegisterMethod("Ectoplasmer.OutOfAmmoFX", NCallOn.AllClients, NMode.Reliable, "eb")
--============================================================================
function Ectoplasmer:Render(delta)

	if Player ~= self.ObjOwner then return end
	if Game.TPP then return end

	if not (self._ActionState == "AltFire" and self.ObjOwner.Ammo.GreenGoo > 0) then
		return
	end

	self:EnableFX(2)
end