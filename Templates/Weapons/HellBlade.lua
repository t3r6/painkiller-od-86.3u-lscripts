o._drain = 0
--============================================================================
function HellBlade:OnCreateEntity()
	MDL.SetMeshVisibility(self._Entity,"pPlainShape1",false)
	self._Idledelay = self.Idledelay
	self:ReloadTextures()
end
--============================================================================
function HellBlade:OnPrecache()
    CloneTemplate("HellBlade.CWeapon"):LoadHUDData()
 	Cache:PrecacheParticleFX("HellBlade_red_flash")
	Cache:PrecacheItem("DarkEnergy.CItem")
	Cache:PrecacheItem("Flying_blade.CItem")
end
--============================================================================
function HellBlade:OnChangeWeapon()
	Hud.NoCrosshair = nil
	if self.r_PainHead then
        if self.ObjOwner._died then
            GObjects:ToKill(self.r_PainHead)
        end
        self.r_PainHead._back = true
        self.BackHeadSFX(self.ObjOwner.ClientID,self.ObjOwner._Entity)
		self.ObjOwner.State = 6
	else
		MDL.SetMeshVisibility(self._Entity,"polySurfaceShape1",true)
	end
end
--============================================================================
function HellBlade:BindTrailSword2(name, joint1, joint2, joint3)
	if self._trailSword2 then
		ENTITY.Release(self._trailSword2)
	end
	self._trailSword2 = self:BindTrail(name, joint1, joint2, joint3)
end

function HellBlade:EndTrailSword2()
	if self._trailSword2 then
		ENTITY.Release(self._trailSword2)
		self._trailSword2 = nil
	end
end
--============================================================================
function HellBlade:ReloadTextures()
	if not self._Entity then return end
    if Cfg.WeaponNormalMap == true then
        if Cfg.WeaponSpecular == false then
            MATERIAL.Replace("models/hellblade_pb","models/hellblade_pb_no_specular")
			MATERIAL.Replace("models/belial_hand_R_pb","models/belial_hand_R_pb_no_specular")
        else
            MATERIAL.Replace("models/hellblade_pb","models/hellblade_pb")
			MATERIAL.Replace("models/belial_hand_R_pb","models/belial_hand_R_pb")
        end
    end
	MDL.EnableNormalMaps(self._Entity,Cfg.WeaponNormalMap)
end
--============================================================================
function HellBlade:LoadHUDData()
	self._matAmmoIcon3 = MATERIAL.Create("HUD/Mw_hud/i_skulls", TextureFlags.NoLOD + TextureFlags.NoMipMaps)
	self._matAmmoIcon4 = MATERIAL.Create("HUD/Mw_hud/i_Dark_energy", TextureFlags.NoLOD + TextureFlags.NoMipMaps)
end
--============================================================================
function HellBlade:DrawHUD(delta)
	local Hud = Hud
	local Cfg = Cfg

    local w,h = SCREEN_WIDTH,SCREEN_HEIGHT
    local sizex, sizey = MATERIAL.Size(Hud._matHUDRight)
	local hudsize = Cfg.HUDSize

	if self._swordaway then
		Hud.NoCrosshair = true
	else
		Hud.NoCrosshair = false
	end

	local ratiow = w/1024
	local ratioh = h/768

	local sub = string.sub
	local format = string.format

	local posx = (1024-52*hudsize)*w/1024
	local y = 768-hudsize*sizey
    if not (INP.IsFireSwitched() ~= (Game.SwitchFire[6] ~= Cfg.SwitchFire[6])) then
		Hud:Quad(self._matAmmoIcon3,posx,(y+hudsize*11)*ratioh,hudsize,false)
		Hud:Quad(self._matAmmoIcon4,posx,(y+hudsize*49)*ratioh,hudsize,false)
		local posx = (1024-118*hudsize)*w/1024
		Hud:DrawDigitsText(posx,(y+hudsize*16)*ratioh,sub(format("%04d",Player.Ammo.Skulls),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.Skulls)
		Hud:DrawDigitsText(posx,(y+hudsize*50)*ratioh,sub(format("%04d",Player.Ammo.DarkEnergy),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.DarkEnergy)
	else
		Hud:Quad(self._matAmmoIcon4,posx,(y+hudsize*11)*ratioh,hudsize,false)
		Hud:Quad(self._matAmmoIcon3,posx,(y+hudsize*49)*ratioh,hudsize,false)
		local posx = (1024-118*hudsize)*w/1024
		Hud:DrawDigitsText(posx,(y+hudsize*16)*ratioh,sub(format("%04d",Player.Ammo.DarkEnergy),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.DarkEnergy)
		Hud:DrawDigitsText(posx,(y+hudsize*50)*ratioh,sub(format("%04d",Player.Ammo.Skulls),-3),0.9*hudsize,Player.s_SubClass.AmmoWarning.Skulls)
	end
end
--============================================================================
function HellBlade:StickShot(nr,player,ox,oy,oz,chdir,side,what,lockobj,lockjoint)
    local s = self:GetSubClass()

    -- create rocket object
   	local obj = GObjects:Add(TempObjName(),CloneTemplate("DarkEnergy.CItem"))
    local x,y,z = ENTITY.PO_GetPawnHeadPos(player._Entity)
    local fv = player.ForwardVector
    --y = y - 0.05
    local orientation = ENTITY.GetOrientation(player._Entity)

    local xmod=0
    local ymod=0
    local zmod=0
-- get change of direction
	if chdir then
		player._koliks[side]=obj
		xmod = side * 0.1
		zmod = 0.9
	else
		if player._koliks[-1] then
			obj.lkolik=player._koliks[-1]
			player._koliks[-1]=nil
		end
		if player._koliks[1] then
			obj.rkolik=player._koliks[1]
			player._koliks[1]=nil
		end

	end
    local tv = Vector:New(ox,oy,oz)
    tv:Rotate(-math.atan(fv.Y),orientation,0)
    obj.Pos:Set(x+fv.X*0.4+tv.X,y+fv.Y*0.4+tv.Y,z+fv.Z*0.4+tv.Z)
    obj.Rot:FromNormalZ(fv.X,fv.Y,fv.Z)
	if lockobj then
		obj.lockedobject = lockobj
		obj.lockedjoint = lockjoint
	end
    obj._lastTraceStartPoint =  obj.Pos:Copy()
    obj.ObjOwner = player
    obj:Apply()
    obj.Damage = s.DarkEnergyDamage
 	if player.HasQuad then
	    obj.Damage = math.floor(obj.Damage * 4)
	end
    obj.EnemyThrowBack = s.EnergyThrowBack
    obj.EnemyThrowUp   = s.EnergyThrowUp
    local speed = s.EnergySpeed
    if player.HasWeaponModifier then
        speed = speed * 1.2
        obj.Damage = obj.Damage * 1.5
    end
	if chdir then
	   local rot = Quaternion:New_FromNormalZ(xmod,ymod,zmod)
	   obj.Rot:FromNormalZ(xmod,ymod,zmod)
	   local sx,sy,sz = rot:TransformVector(fv.X,fv.Y,fv.Z)
           ENTITY.SetVelocity(obj._Entity,sx*speed,sy*speed,sz*speed)
        else
		ENTITY.SetVelocity(obj._Entity,fv.X*speed,fv.Y*speed,fv.Z*speed)
	end

    ENTITY.PO_EnableGravity(obj._Entity,false)
end

function HellBlade:LockTarget()
	local lockobj, j
	if self.ObjOwner.HasWeaponModifier == true then
		lockobj, j = self:LockTargetRadius()
	else
		for i,x in {-1, 1} do
			for k,y in {-1, 1} do
				lockobj, j = self:TraceToTarget(x, y)
				if lockobj then return lockobj, j end
			end
		end
		lockobj, j = self:TraceToTarget(1, 2)
		if lockobj then return lockobj, j end
		lockobj, j = self:TraceToTarget(2, 1)
		if lockobj then return lockobj, j end
		lockobj, j = self:TraceToTarget(2, -1)
		if lockobj then return lockobj, j end
		lockobj, j = self:TraceToTarget(-2, 1)
		if lockobj then return lockobj, j end
		lockobj, j = self:TraceToTarget(1, -2)
		if lockobj then return lockobj, j end
		lockobj, j = self:TraceToTarget(-1, 2)
		if lockobj then return lockobj, j end
		for i,x in {-2, 2} do
			for k,y in {-2, 2} do
				lockobj = self:TraceToTarget(x, y)
				if lockobj then return lockobj, j end
			end
		end
		lockobj, j = self:TraceToTarget(0, 0)
	end
	return lockobj, j
end

function HellBlade:LockTargetRadius()
	local lockobj, j
	local s = self:GetSubClass()
    local cx,cy,cz = ENTITY.PO_GetPawnHeadPos(self.ObjOwner._Entity)                
    local fv = self.ObjOwner.ForwardVector
    local rot = Quaternion:New_FromNormalZ(fv.X,fv.Y,fv.Z) 
    for i=1,s.HowManyTraces do
        local r = s.LockingRadius
        local sx,sy = RadiusRandom2D(r)
        local lockdist = s.LockingDistance
        sx,sy,sz = rot:TransformVector(sx,sy,lockdist)
        local b,d,x,y,z,nx,ny,nz,he,e = self.ObjOwner:TraceToPoint(cx+sx,cy+sy,cz+sz)
		lockobj = EntityToObject[e] -- LUA gameobject
		if lockobj and (lockobj._Class == "CActor" or (lockobj._Class == "CPlayer" and (not MPGameRules[MPCfg.GameMode].Teams or lockobj.Team ~= self.ObjOwner.Team))) then
			if Dist3D(x,y,z,cx,cy,cz) <= lockdist then
				local j = MDL.GetJointFromHavokBody(e, he)
				return lockobj, j
			end
		end
	end
	return nil
end

function HellBlade:TraceToTarget(xmod, ymod)
	local s = self:GetSubClass()
	local lockobj
	local cx,cy,cz = ENTITY.PO_GetPawnHeadPos(self.ObjOwner._Entity)
	local fv = self.ObjOwner.ForwardVector
	local rot = Quaternion:New_FromNormalZ(fv.X,fv.Y,fv.Z)
	local sx,sy,sz = rot:TransformVector(0,0,s.LockingDistance)
	local b,d,x,y,z,nx,ny,nz,he,e = self.ObjOwner:TraceToPoint(cx+sx+xmod,cy+sy+ymod,cz+sz)
    lockobj = EntityToObject[e] -- LUA gameobject
	if lockobj and (lockobj._Class == "CActor" or (lockobj._Class == "CPlayer" and (not MPGameRules[MPCfg.GameMode].Teams or lockobj.Team ~= self.ObjOwner.Team))) then
		if Dist3D(x,y,z,cx,cy,cz) <= s.LockingDistance then
			local j = MDL.GetJointFromHavokBody(e, he)
			return lockobj, j
		end
	end
	return nil
end

--============================================================================
function HellBlade:Fire() -- Stake
	if not self._swordaway then
		local s = self:GetSubClass()
		if self.ObjOwner.Ammo.Skulls > s.Ammolimit then
			-- try to lock target
			self.lockobj, self.lockjoint = self:LockTarget()
			if Game.GMode == GModes.SingleGame then
				local action = {
					{"L:p:StickShot(1,p.ObjOwner,0,0,0,false,0,0,p.lockobj,p.lockjoint)"},
					{"Wait:0.1"},
					{"L:p.lockobj, p.lockjoint = p:LockTarget()"},
					{"L:p:StickShot(2,p.ObjOwner,-1,-0.12,0,true,-1,0,p.lockobj,p.lockjoint)"},
					{"L:p:StickShot(4,p.ObjOwner,1,-0.12,0,true,1,0,p.lockobj,p.lockjoint)"},
				}
				AddAction(action,self)
			else
				local action = {
					{"L:p:StickShot(2,p.ObjOwner,-1,-0.12,0,true,-1,0,p.lockobj,p.lockjoint)"},
					{"L:p:StickShot(4,p.ObjOwner,1,-0.12,0,true,1,0,p.lockobj,p.lockjoint)"},
				}
				AddAction(action,self)
			end

			self.FireSFX(self.ObjOwner._Entity)
		else
			self.OutOfAmmoFX(self.ObjOwner._Entity,1)
			self.ShotTimeOut = s.FireTimeout
		end

		PlayLogicSound("FIRE",PX,PY,PZ,12,24,Player)
	end
end
--============================================================================
function HellBlade:AltFire()
	if not self._swordaway and ( self.ObjOwner.Ammo.DarkEnergy > 10 or Game.NoAmmoLoss ) then
        -- create rocket object
        local obj = GObjects:Add(TempObjName(),CloneTemplate("Flying_blade.CItem"))
        -- set position
        local x,y,z = ENTITY.PO_GetPawnHeadPos(self.ObjOwner._Entity)
        local fv = self.ObjOwner.ForwardVector

        obj._lastTraceStartPoint =  Vector:New(x,y,z)
        obj.Pos:Set(x+fv.X*1.7,y+fv.Y*1.7,z+fv.Z*1.7)
        obj.ObjOwner = self.ObjOwner
        obj._OE = self.ObjOwner._Entity
        obj._spinning = true
        obj:Apply()
        ENTITY.PO_EnableGravity(obj._Entity,false)
--        MDL.SetAnim(obj._Entity,"opened",false,1,0)

        local s = self:GetSubClass()

        obj.Damage = s.PainHeadSpinningDamage
        if self.ObjOwner.HasQuad then
            obj.Damage = math.floor(obj.Damage * 4)
        end

        obj.BackSpeed = s.PainHeadBackSpeed
        obj.Range = s.PainHeadRange
        self.r_PainHead = obj
		self._weaponwalk = true

        local speed =  s.PainHeadSpinningSpeed
		obj.speed = speed
		obj.sidespeed = s.Sidespeed
		obj.fv=Vector:New(fv.X,fv.Y,fv.Z)
        ENTITY.SetVelocity(obj._Entity,fv.X*speed,fv.Y*speed,fv.Z*speed)
        ENTITY.PO_EnableGravity(obj._Entity,false)
        self.AltFireSFX(self.ObjOwner._Entity)
	else
		if self.r_PainHead then
            self.r_PainHead._back = true
        	self.ShotTimeOut = 10
        end
    end
end
--============================================================================
function HellBlade:OnTick(delta)
	if self.r_PainHead and not self.r_PainHead._Entity then
	    self.BackHeadSFX(self.ObjOwner.ClientID,self.ObjOwner._Entity)
	end
end
--============================================================================
function HellBlade:OnUpdate()

	if self.Animation == "idle" then
		self._Idledelay = self._Idledelay -1
	else
		self._Idledelay = self.Idledelay
	end

	if Game.GMode ~= GModes.MultiplayerClient then
		if self.r_PainHead and self.r_PainHead._Entity then
			if self.ObjOwner._jammed then
				self.r_PainHead._back = true
				self._altfire = false
				return
			end
			
			if self._drain < 1 then
				local t = Templates["HellBlade.CWeapon"]
				local s = t:GetSubClass()
				self._drain = s.DrainInterval
				self.Drain(self.ObjOwner._Entity,self.ObjOwner.Ammo.DarkEnergy)
			else
				self._drain = self._drain - 1
			end
		end
	end
end
--============================================================================
function HellBlade:Drain(pe,ammo)
    local player = EntityToObject[pe]
    if player then
        if not Game.NoAmmoLoss then ammo = ammo - 1 end
		if ammo < 1 then
			ammo = 0
			local cw = player.Weapons[6]
			if cw.r_PainHead then cw.r_PainHead._back = true end
		end
		player.Ammo.DarkEnergy = ammo
	end
end
Network:RegisterMethod("HellBlade.Drain", NCallOn.ServerAndAllClients, NMode.Reliable, "eu")
--============================================================================
function HellBlade:OnFinishAnim(anim)
    if anim == "throw" then
        self:SetAnim("control",true)
    elseif anim == "idle1" then
		self:SetAnim("idle")
	end
end
--============================================================================
-- NET EVENTS
--============================================================================
function HellBlade:FireSFX(pe)
    local player = EntityToObject[pe]

    local t = Templates["HellBlade.CWeapon"]
    local s = t:GetSubClass()
    local x,y,z = ENTITY.GetPosition(pe)

    -- update ammo on proper client and server
    if player then
		if player._Class ~= "CPlayer" then MsgBox("Bad player object: "..player._Class) end
		if not Game.NoAmmoLoss then
			if Game.GMode == GModes.SingleGame then
				player.Ammo.Skulls = player.Ammo.Skulls - 3
			else
				player.Ammo.Skulls = player.Ammo.Skulls - 2
			end
		end
        if player.Ammo.Skulls < 0 then player.Ammo.Skulls = 0 end
        -- set next shot timeout
        local cw = player:GetCurWeapon()
        cw.ShotTimeOut =  s.FireTimeout
        cw._ActionState = "Idle"
        cw:ForceAnim("attack1",false)

        local action = {
			{"L:p:SndEnt('dark_swish',"..pe..")"},
            {"Wait:0.1"},
            {"L:p:SndEnt('dark_swish',"..pe..")"},
            {"Wait:0.1"},
            {"L:p:SndEnt('dark_swish',"..pe..")"},
        }
        AddAction(action,t)
		cw._fxflash = BindFX(cw._Entity,"HellBlade_red_flash",0.4,"RightHand",0,0.5,2)
    end

    QuadSound(pe)
end
Network:RegisterMethod("HellBlade.FireSFX", NCallOn.ServerAndAllClients, NMode.Reliable, "e")
-- potwierdzony poniewaz i tak doklei sie do komunikatu stworzenia nowego entity kolka
--============================================================================
function HellBlade:AltFireSFX(pe)
    local player = EntityToObject[pe]

    local t = Templates["HellBlade.CWeapon"]
    local s = t:GetSubClass()
    local x,y,z = ENTITY.GetPosition(pe)

    -- update ammo on proper client and server
    if player then
		player.State=61
        if not Game.NoAmmoLoss then player.Ammo.DarkEnergy = player.Ammo.DarkEnergy - 10 end
        if player.Ammo.DarkEnergy < 0 then player.Ammo.DarkEnergy = 0 end
        -- set next shot timeout
 		t:SndEnt("throw_swish",pe)

        local cw = player:GetCurWeapon()
        cw.ShotTimeOut   =  s.AltFireTimeout
        cw._ActionState = "Idle" -- bo korzystamy z timeout'a
		cw._swordaway = true
        if player == Player then
            cw:ForceAnim("throw",false)
			MDL.SetMeshVisibility(cw._Entity,"polySurfaceShape1",false)
        end
		cw._drain = s.DrainInterval
    end
    QuadSound(pe)
end
Network:RegisterMethod("HellBlade.AltFireSFX", NCallOn.ServerAndAllClients, NMode.Reliable, "e")
--============================================================================
function HellBlade:OutOfAmmoFX(entity,fire)
    Templates["HellBlade.CWeapon"]:SndEnt("out_of_ammo",entity)
end
Network:RegisterMethod("HellBlade.OutOfAmmoFX", NCallOn.AllClients, NMode.Reliable, "eb")
--============================================================================
function HellBlade:BackHeadSFX(pe)
    local player = EntityToObject[pe]
    local t = Templates["RazorCube.CWeapon"]
    if player then
        local cw = player.Weapons[6]
        cw._ActionState = "End"
		MDL.SetMeshVisibility(cw._Entity,"polySurfaceShape1",true)
        cw:ForceAnim("catch",false)
        cw.r_PainHead = nil
		Game:Print("BACKHEAD")
        cw._spinning = nil
		cw._swordaway = false
		cw._weaponwalk = false
        cw._painHeadEntity = nil
        player.State = 6
        cw._ActionState = "Idle"
    end
    t:SndEnt("head_reload",pe)
end
Network:RegisterMethod("HellBlade.BackHeadSFX", NCallOn.ServerAndAllClients, NMode.ReliableForSingle, "e")
