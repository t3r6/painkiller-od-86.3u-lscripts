o._ShotInterval = 0
o._OutOfAmmoTimeout = 0
o._GTime = 3
--============================================================================
function Screamer:OnReleaseEntity()
	PARTICLE.Die(self._fxblood)
	PARTICLE.Die(self._fxsaliva)

	if self._sndLoop then
		SOUND2D.Delete(self._sndLoop)
	end
	if self._electroLoop then
		SOUND2D.Delete(self._electroLoop)
	end

end
--============================================================================
function Screamer:OnCreateEntity()
--	self._fxblood = BindFX(self._Entity,"Screamer_blood_leak",0.15,"bk_bone1",-0.07,0.07,0.3)  -- levoprava/hornodolni/predozadni
	self._fxsaliva = BindFX(self._Entity,"Screamer_green_saliva",0.5,"tongue_tip",-0.1,0.02,0)

	self._sndLoop = SOUND2D.Create(self:GetSndInfo("laser_loop",true),false,true)
	self._electroLoop = SOUND2D.Create(self:GetSndInfo("laser_electro_loop",true),false,true)
	self._Idledelay = self.Idledelay

	self:ReloadTextures()
end
--============================================================================
function o:OnChangeWeapon()
	self.ObjOwner.State = 5
	SOUND2D.Stop(self._sndLoop)
	SOUND2D.Stop(self._electroLoop)
	self._OutOfAmmoTimeout = 1
end

--============================================================================
function Screamer:OnPrecache()
	CloneTemplate("Screamer.CWeapon"):LoadHUDData()
	Cache:PrecacheParticleFX("shotgunHitWater")
--	Cache:PrecacheParticleFX("Screamer_blood_leak")
	Cache:PrecacheParticleFX("Screamer_green_flash")
	Cache:PrecacheParticleFX("Screamer_beam_hit")
	Cache:PrecacheParticleFX("Screamer_green_saliva")
	Cache:PrecacheItem("BrokenSoul.CItem")
	Cache:PrecacheDecal("splash")
	Cache:PrecacheDecal("electro")
	MATERIAL.Create("particles/trailscreamer")
	MATERIAL.Create("particles/spaw")
end
--============================================================================
function Screamer:ReloadTextures()
	if not self._Entity then return end
	if Cfg.WeaponNormalMap == true then
		if Cfg.WeaponSpecular == false then
			MATERIAL.Replace("models/screamer_pb","models/screamer_pb_no_specular")
			MATERIAL.Replace("models/belial_hand_R_pb","models/belial_hand_R_pb_no_specular")
		else
			MATERIAL.Replace("models/screamer_pb","models/screamer_pb")
			MATERIAL.Replace("models/belial_hand_R_pb","models/belial_hand_R_pb")
		end
	end
	MDL.EnableNormalMaps(self._Entity,Cfg.WeaponNormalMap)
end
--============================================================================
function Screamer:LoadHUDData()
	self._matAmmoIcon = MATERIAL.Create("HUD/Mw_hud/i_Brain_worms", TextureFlags.NoLOD + TextureFlags.NoMipMaps)
	self._matScreamerIcon = MATERIAL.Create("HUD/Mw_hud/i_broken_souls", TextureFlags.NoLOD + TextureFlags.NoMipMaps)
end
--============================================================================
function Screamer:DrawHUD(delta)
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
	if not (INP.IsFireSwitched() ~= (Game.SwitchFire[5] ~= Cfg.SwitchFire[5])) then
		Hud:Quad(self._matAmmoIcon,(1024-52*hudsize)*ratiow,(y+hudsize*11)*ratioh,hudsize,false)
		Hud:Quad(self._matScreamerIcon,(1024-55*hudsize)*ratiow,(y+hudsize*46)*ratioh,hudsize,false)
		Hud:DrawDigitsText(posx,(y+hudsize*16)*ratioh,sub(format("%03d",Player.Ammo.BrainWorms),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.BrainWorms)
		Hud:DrawDigitsText(posx,(y+hudsize*50)*ratioh,sub(format("%03d",Player.Ammo.BrokenSouls),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.BrokenSouls)
	else
		Hud:Quad(self._matAmmoIcon,(1024-52*hudsize)*ratiow,(y+hudsize*47)*ratioh,hudsize,false)
		Hud:Quad(self._matScreamerIcon,(1024-55*hudsize)*ratiow,(y+hudsize*12)*ratioh,hudsize,false)
		Hud:DrawDigitsText(posx,(y+hudsize*16)*ratioh,sub(format("%03d",Player.Ammo.BrokenSouls),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.BrokenSouls)
		Hud:DrawDigitsText(posx,(y+hudsize*50)*ratioh,sub(format("%03d",Player.Ammo.BrainWorms),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.BrainWorms)
	end
end
--============================================================================
-- FIRE - BULLET (Server Side)
--============================================================================
function Screamer:Fire()
	if self.ObjOwner.Ammo.BrainWorms > 0 then
		self.StartFireFX(self.ObjOwner.ClientID, self.ObjOwner._Entity, self.ObjOwner.Ammo.BrainWorms)
	else
		local s = self:GetSubClass()
		if self._OutOfAmmoTimeout <= 0 then
			self._OutOfAmmoTimeout = s.FireTimeout * 10
			self.OutOfAmmoFX(self.ObjOwner._Entity,1)
		end
		self._ActionState = "Idle"
		self._fire = false
	end
end

--============================================================================
function Screamer:StartFireFX(pe,ammo)
	local player = EntityToObject[pe]

	if player then
		local cw = player:GetCurWeapon()
		player.Ammo.BrainWorms = ammo
		cw.ShotTimeOut = 0 --s.FireTimeout
		cw:ForceAnim("attack1",true)
		cw:SndEnt("laser_start",pe)
		cw:SndEnt("laser_start_voice",pe)
		QuadSound(pe)
		player.State = 51
		if player == Player then
			SOUND2D.SetLoopCount(cw._sndLoop,0)
			SOUND2D.Play(cw._sndLoop)
			SOUND2D.SetLoopCount(cw._electroLoop,0)
			SOUND2D.Play(cw._electroLoop)
			cw._ActionState = "Fire"
		end
	end
end
Network:RegisterMethod("Screamer.StartFireFX", NCallOn.ServerAndSingleClient, NMode.Reliable, "eu")

--============================================================================
function Screamer:OnFinishFire()
	self.FinishFireFX(self.ObjOwner.ClientID, self.ObjOwner._Entity, self.ObjOwner.Ammo.BrainWorms)
end

function Screamer:FinishFireFX(pe,ammo)
	local player = EntityToObject[pe]
	if not player then return end

	player.Ammo.BrainWorms = ammo
	local cw = player:GetCurWeapon()
	cw._ActionState = "Idle"
	cw._fire = false
	player.State = 5
	if player == Player then
		SOUND2D.Stop(cw._sndLoop)
		SOUND2D.Stop(cw._electroLoop)
		if cw._OutOfAmmoTimeout <= 0 then
			local s = Templates["Screamer.CWeapon"]:GetSubClass()
			cw._OutOfAmmoTimeout = s.FireTimeout * 10
			cw:SndEnt("laser_end",pe)
		end
	end
end
Network:RegisterMethod("Screamer.FinishFireFX", NCallOn.ServerAndSingleClient, NMode.Reliable, "eu")

function Screamer:FinishAltFireFX(entity, ammo)
	local player = EntityToObject[entity]
	if not player then return end
	if ammo < 1 then
		local w = player:GetCurWeapon()
		w:ForceAnim("idle",true)
	end
end
Network:RegisterMethod("Screamer.FinishAltFireFX", NCallOn.ServerAndSingleClient, NMode.Reliable, "eu")
--============================================================================
function Screamer:OnFinishAnim(anim)
	if anim == "idle1" then
		self:SetAnim("idle")
	end
end
--============================================================================
function Screamer:Render()
	if WORLD.IsGamePaused() or Player ~= self.ObjOwner then return end

	if self._ActionState == "Fire" and self.ObjOwner.Ammo.BrainWorms > 0 then
		local fv = self.ObjOwner.ForwardVector
		local j = MDL.GetJointIndex(self._Entity, "head_bone")
		local px,py,pz = MDL.TransformPointByJoint(self._Entity,j,self.lefteye.X,self.lefteye.Y,self.lefteye.Z)--,0,0,0)
		local pzx,pzy,pzz = MDL.TransformPointByJoint(self._Entity,j,self.righteye.X,self.righteye.Y,self.righteye.Z)--,0,0,0)

		ENTITY.RemoveFromIntersectionSolver(self.ObjOwner._Entity)
		local b,d,tx,ty,tz,nx,ny,nz,he,e = WORLD.LineTrace(px,py,pz,px+fv.X*20000,py+fv.Y*20000,pz+fv.Z*20000)
		local b1,d1,tx1,ty1,tz1,nx1,ny1,nz1,he1,e1 = WORLD.LineTrace(pzx,pzy,pzz,pzx+fv.X*20000,pzy+fv.Y*20000,pzz+fv.Z*20000)
		ENTITY.AddToIntersectionSolver(self.ObjOwner._Entity)

		local white = R3D.RGB(255,255,255)
		local color = R3D.RGB(240,44,40)

		local t = Templates["Screamer.CWeapon"]
		if b and e then
			R3D.DrawSprite1DOF(px,py,pz,tx,ty,tz,0.1,white,"particles/trailscreamer")
			local points={Vector:New(px,py,pz), Vector:New(tx,ty,tz)}
			if not Cfg.LowQualityMultiplayerSFX or Game.GMode == GModes.SingleGame then
				self:DrawBezierLine(points,2,1,FRand(0.1, 0.4),color)
				self:DrawBezierLine(points,2,1,FRand(0.1, 0.4),color)
			end
			if not SOUND2D.IsPlaying(self._sndGeoFry) then
			 	SOUND2D.SetLoopCount(self._sndGeoFry,0)
				SOUND2D.Play(self._sndGeoFry)
			end
			local r = Quaternion:New_FromNormal(nx,ny,nz)
			if ENTITY.IsWater(e) then
				if math.random(1,5) == 1 then
					ENTITY.SpawnDecal(e,'splash',tx,ty,tz,nx,ny,nz)
					AddPFX("shotgunHitWater",0.3,Vector:New(tx,ty,tz),r)
					t:Snd3D("screamer_hitwall",tx,ty,tz)
				end
			else
				ENTITY.SpawnDecal(e,'electro',tx,ty,tz,nx,ny,nz)
				AddPFX("Screamer_beam_hit",0.42,Vector:New(tx,ty,tz),r)
			end
		else
			R3D.DrawSprite1DOF(px,py,pz,px+fv.X*20000,py+fv.Y*20000,pz+fv.Z*20000,0.1,white,"particles/trailscreamer")
			local points={Vector:New(px,py,pz), Vector:New(px+fv.X*20000,py+fv.Y*20000,pz+fv.Z*20000)}
			if not Cfg.LowQualityMultiplayerSFX or Game.GMode == GModes.SingleGame then
				self:DrawBezierLine(points,2,1,FRand(0.1, 0.4),color)
				self:DrawBezierLine(points,2,1,FRand(0.1, 0.4),color)
			end
		end
		if b1 and e1 then
			R3D.DrawSprite1DOF(pzx,pzy,pzz,tx1,ty1,tz1,0.1,white,"particles/trailscreamer")
			local points2={Vector:New(pzx,pzy,pzz), Vector:New(tx1,ty1,tz1)}
			if not Cfg.LowQualityMultiplayerSFX or Game.GMode == GModes.SingleGame then
				self:DrawBezierLine(points2,2,1,FRand(0.1, 0.4),color)
				self:DrawBezierLine(points2,2,1,FRand(0.1, 0.4),color)
			end
			if not SOUND2D.IsPlaying(self._sndGeoFry) then
				SOUND2D.SetLoopCount(self._sndGeoFry,0)
				SOUND2D.Play(self._sndGeoFry)
			end
			local r = Quaternion:New_FromNormal(nx1,ny1,nz1)
			if ENTITY.IsWater(e1) then
				if math.random(1,5) == 1 then
					ENTITY.SpawnDecal(e1,'splash',tx1,ty1,tz1,nx1,ny1,nz1)
					AddPFX("shotgunHitWater",0.3,Vector:New(nx1,ny1,nz1),r)
					t:Snd3D("screamer_hitwall",tx1,ty1,tz1)
				end
			else
				ENTITY.SpawnDecal(e1,'electro',tx1,ty1,tz1,nx1,ny1,nz1)
				AddPFX("Screamer_beam_hit",0.42,Vector:New(tx1,ty1,tz1),r)
			end
		else
			R3D.DrawSprite1DOF(pzx,pzy,pzz,pzx+fv.X*20000,pzy+fv.Y*20000,pzz+fv.Z*20000,0.1,white,"particles/trailscreamer")
			local points2={Vector:New(pzx,pzy,pzz), Vector:New(pzx+fv.X*20000,pzy+fv.Y*20000,pzz+fv.Z*20000)}
			if not Cfg.LowQualityMultiplayerSFX or Game.GMode == GModes.SingleGame then
				self:DrawBezierLine(points2,2,1,FRand(0.1, 0.4),color)
				self:DrawBezierLine(points2,2,1,FRand(0.1, 0.4),color)
			end
		end
	end
end

--============================================================================
function Screamer:OnUpdate()
	local s = Templates["Screamer.CWeapon"]:GetSubClass()
	if self._ActionState == "Fire" and self.ObjOwner.Ammo.BrainWorms > 0 then
		if self.ObjOwner._jammed then
			self:OnFinishFire()
			self._fire = false
			return
		end

		self._ShotInterval = self._ShotInterval - 1
		if self._ShotInterval <= 0 then
			if not Game.NoAmmoLoss then
				if Game.GMode == GModes.SingleGame then
					if self.ObjOwner.HasWeaponModifier == true then
						if math.random(100) < 15 then self.ObjOwner.Ammo.BrainWorms = self.ObjOwner.Ammo.BrainWorms - 1 end
					else
						if math.random(100) < 30 then self.ObjOwner.Ammo.BrainWorms = self.ObjOwner.Ammo.BrainWorms - 1 end
					end
				else
					if self._GTime < 0 then
						if self.ObjOwner.HasWeaponModifier == true then
							self._GTime = 6
						else
							self._GTime = 3
						end
						self.ObjOwner.Ammo.BrainWorms = self.ObjOwner.Ammo.BrainWorms - 1
					else
						self._GTime = self._GTime - 1
					end
				end
			end
			self._ShotInterval = s.FireTimeout

			if Game.GMode ~= GModes.MultiplayerClient then
				if self.ObjOwner.Ammo.BrainWorms <= 0 then
					self.ObjOwner.Ammo.BrainWorms = 0
					self:OnFinishFire()
				end
			end
		end

		if Game.GMode ~= GModes.MultiplayerClient then
			local fv = self.ObjOwner.ForwardVector
			local fx,fy,fz =fv.X,fv.Y,fv.Z
			if Game.GMode == GModes.SingleGame then
				local j = MDL.GetJointIndex(self._Entity, "head_bone")
				local px,py,pz = MDL.TransformPointByJoint(self._Entity,j,self.lefteye.X,self.lefteye.Y,self.lefteye.Z)--,0,0,0)
				local pzx,pzy,pzz = MDL.TransformPointByJoint(self._Entity,j,self.righteye.X,self.righteye.Y,self.righteye.Z)--,0,0,0)
				ENTITY.RemoveFromIntersectionSolver(self.ObjOwner._Entity)
				local b,d,tx,ty,tz,nx,ny,nz,he,e = WORLD.LineTrace(pzx,pzy,pzz,px+fx*20000,py+fy*20000,pz+fz*20000)
				local b1,d1,tx1,ty1,tz1,nx1,ny1,nz1,he1,e1 = WORLD.LineTrace(px,py,pz,pzx+fx*20000,pzy+fy*20000,pzz+fz*20000)
				ENTITY.AddToIntersectionSolver(self.ObjOwner._Entity)
				if b and e then
					local obj = EntityToObject[e]
					if obj and obj.OnDamage then
						if math.random(100) < 50 then
							local damage = s.BeamDamage
							if self.ObjOwner.HasQuad then
								damage = math.floor(damage * 4)
							end
							obj:OnDamage(damage,self.ObjOwner,AttackTypes.Laser,tx,ty,tz,nx,ny,nz,he)
						end
					end
				end
				if b1 and e1 then
					local obj = EntityToObject[e1]
					if obj and obj.OnDamage then
						if math.random(100) < 50 then
							local damage = s.BeamDamage
							if self.ObjOwner.HasQuad then
								damage = math.floor(damage * 4)
							end
							obj:OnDamage(damage,self.ObjOwner,AttackTypes.Laser,tx1,ty1,tz1,nx1,ny1,nz1,he1)
						end
					end
				end
			else
				local cx,cy,cz = ENTITY.PO_GetPawnHeadPos(self.ObjOwner._Entity)
				ENTITY.RemoveFromIntersectionSolver(self.ObjOwner._Entity)
				local b,d,tx,ty,tz,nx,ny,nz,he,e = WORLD.LineTrace(cx,cy,cz,fx*20000,fy*20000,fz*20000)
				ENTITY.AddToIntersectionSolver(self.ObjOwner._Entity)
				if b and e then
					ENTITY.SpawnDecal(e,'electro',tx,ty,tz,nx,ny,nz)
					local r = Quaternion:New_FromNormal(nx,ny,nz)
					AddPFX("Screamer_beam_hit",0.42,Vector:New(tx,ty,tz),r)
					local obj = EntityToObject[e]
					if obj and obj.OnDamage then
						if math.random(100) < 50 then
							local damage = s.BeamDamage
							if self.ObjOwner.HasQuad then
								damage = math.floor(damage * 4)
							end
							obj:OnDamage(damage,self.ObjOwner,AttackTypes.Laser,tx,ty,tz,nx,ny,nz,he)
						end
					end
				end
			end
		end
	else
		if self.Animation == "idle" then
			self._Idledelay = self._Idledelay - 1
		else
			self._Idledelay = self.Idledelay
		end

		self._OutOfAmmoTimeout = self._OutOfAmmoTimeout - 1
		if self._OutOfAmmoTimeout < 0 then
			self._OutOfAmmoTimeout = 0
		end
	end
end


--============================================================================
-- ALT FIRE
--============================================================================
function Screamer:AltFire()
	local s = self:GetSubClass()
	if self.ObjOwner.Ammo.BrokenSouls > 0  then

		local damage = s.ScreamDamage
		if self.ObjOwner.HasQuad then
			damage = math.floor(damage * 4)
		end

		local speed = s.ScreamSpeed
		if self.ObjOwner.HasWeaponModifier then
			speed = speed * 1.2
			damage = damage * 1.5
		end

		local x,y,z = ENTITY.PO_GetPawnHeadPos(self.ObjOwner._Entity)
		local fv = self.ObjOwner.ForwardVector
		local orientation = ENTITY.GetOrientation(self.ObjOwner._Entity)

		local v=2*math.pi
		local c = v / (s.ScreamDiv)
		local central = true
		local centersteps = {nil, nil, true, nil, nil, true, nil, true}
		local i,st = 0,0
		local istep = 1/s.StepScream
		local threshold = 4*istep
		local cos,sin,atan = math.cos,math.sin,math.atan
		while i < v do
			local dist = istep
			while dist < 1 do
				local obj = GObjects:Add(TempObjName(),CloneTemplate("BrokenSoul.CItem"))
				--krouzek
				local xmod = cos(i+dist)*dist
				local ymod = sin(i+dist)*dist
				if dist == threshold and central then
					obj.Central = 1
				end
				local tv = Vector:New(xmod,ymod,0)
				tv:Rotate(-atan(fv.Y),orientation,0)
				obj.Pos:Set(x+fv.X*0.4+tv.X,y+fv.Y*0.4+tv.Y,z+fv.Z*0.4+tv.Z)

				obj.ObjOwner = self.ObjOwner
				obj:Apply()
				obj.Damage = damage

				obj.EnemyThrowBack = s.ScreamEnemyThrowBack
				obj.EnemyThrowUp   = s.ScreamEnemyThrowUp

				ENTITY.SetVelocity(obj._Entity,fv.X*speed,fv.Y*speed,fv.Z*speed)
				ENTITY.PO_EnableGravity(obj._Entity,false)
				dist = dist + istep
			end
			st = st + 1
			if centersteps[st] then
				central = true
			else
				central = false
			end
			i = i + c
		end
		--central projectile
		local obj = GObjects:Add(TempObjName(),CloneTemplate("BrokenSoul.CItem"))
		obj.Pos:Set(x+fv.X*0.4,y+fv.Y*0.4,z+fv.Z*0.4)
		obj.Central = 1
		obj.ObjOwner = self.ObjOwner
		obj:Apply()
		obj.Damage = damage

		obj.EnemyThrowBack = s.ScreamEnemyThrowBack
		obj.EnemyThrowUp   = s.ScreamEnemyThrowUp

		ENTITY.SetVelocity(obj._Entity,fv.X*speed,fv.Y*speed,fv.Z*speed)
		ENTITY.PO_EnableGravity(obj._Entity,false)

		-- launch SpecialFX on all clients
		self.AltFireSFX(self.ObjOwner._Entity)
	else
		if self._OutOfAmmoTimeout <= 0 then
			self.OutOfAmmoFX(self.ObjOwner._Entity,2)
			self._OutOfAmmoTimeout = s.AltFireTimeout
		end
		self.ShotTimeOut = s.AltFireTimeout
	end
end
--============================================================================
-- NET EVENTS
--============================================================================
function Screamer:AltFireSFX(pe)
	local player = EntityToObject[pe]
	local t = Templates["Screamer.CWeapon"]
	local s = t:GetSubClass()
	local x,y,z = ENTITY.GetPosition(pe)

	-- update ammo on proper client and server
	if player then
		if not Game.NoAmmoLoss then player.Ammo.BrokenSouls = player.Ammo.BrokenSouls - 5 end
		if player.Ammo.BrokenSouls < 0 then player.Ammo.BrokenSouls = 0 end
		-- set next shot timeout
		local cw = player:GetCurWeapon()
		cw._OutOfAmmoTimeout = s.AltFireTimeout
		cw.ShotTimeOut =  s.AltFireTimeout
		cw._ActionState = "Idle"
		cw:ForceAnim("attack2",false)
		cw._fxflash = BindFX(cw._Entity,"Screamer_green_flash",0.25,"tongue_base",0.1,0,0)
	end
	if Game._EarthQuakeProc then
		local g = Templates["Grenade.CItem"]
		Game._EarthQuakeProc:Add(x,y,z, 5, g.ExplosionCamDistance, g.ExplosionCamMove, g.ExplosionCamRotate, false)
	end
	t:SndEnt("scream1",pe)
	t:SndEnt("screamer_shoot",pe)
	QuadSound(pe)
end
Network:RegisterMethod("Screamer.AltFireSFX", NCallOn.ServerAndAllClients, NMode.Reliable, "e")
--============================================================================
function Screamer:OutOfAmmoFX(entity,fire)
	Templates["Screamer.CWeapon"]:SndEnt("out_of_ammo",entity)
end
Network:RegisterMethod("Screamer.OutOfAmmoFX", NCallOn.AllClients, NMode.Reliable, "eb")
--============================================================================
function Screamer:DrawBezierLine(points,parts,mode,size,color)
	local va = VARRAY.Create()
	for i,o in points do
		VARRAY.AddPoint(va,o.X,o.Y,o.Z)
	end
	local spr = R3D.Spr_Create(size,color,"particles/spaw",mode)
	for i=0,parts do
		local px,py,pz = VARRAY.GetBezierPoint(va,i/(parts-1))
		R3D.Spr_AddPoint(spr,px,py,pz)
	end
	R3D.Spr_Render(spr)
	VARRAY.Delete(va)
end
--============================================================================