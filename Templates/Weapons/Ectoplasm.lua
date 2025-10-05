-- =======================================================================================
function Ectoplasm:OnInitTemplate()
    self:ReplaceFunction("_Synchronize","Synchronize")
    self:ReplaceFunction("Synchronize","nil")
    self.BindedActorIndex = 0
end
-- =======================================================================================
function Ectoplasm:Update()
    if self.TimeToLive then
		if self.TimeToLive > 0 then
			self.TimeToLive = self.TimeToLive - 1
    	end
	else
		GObjects:ToKill(self)
	end
end
--============================================================================
function Ectoplasm:OnPrecache()
	Cache:PrecacheParticleFX("GrenadeSmoke")
	Cache:PrecacheParticleFX("EctoplasmHitWall")
	Cache:PrecacheParticleFX("Ectoplasmflame")
	Cache:PrecacheItem("Grenade.CItem")
	Cache:PrecacheItem("stake_imp.CItem")
	Cache:PrecacheDecal('Ectoplasm')
    Cache:PrecacheSounds("actor/hellangel/hella-throw-molotov")
    Cache:PrecacheSounds("weapons/Ectoplasm/Ectoplasm_onfly-loop")
    Cache:PrecacheSounds("impacts/barrel-wood-fire-loop")
end
-- =======================================================================================
function Ectoplasm:OnCreateEntity()

    ENTITY.EnableNetworkSynchronization(self._Entity,true,false,2)
    ENTITY.SetSynchroString(self._Entity,"Ectoplasm.CItem")

    if Game.GMode == GModes.SingleGame then
        self:PO_Create(BodyTypes.FromMesh,nil,ECollisionGroups.Noncolliding)
    else
        self:PO_Create(BodyTypes.Sphere,0.001,ECollisionGroups.Noncolliding)
    end

    ENTITY.RemoveFromIntersectionSolver(self._Entity)
    ENTITY.PO_SetMovedByExplosions(self._Entity, false)

    self:Client_OnCreateEntity(self._Entity)
    if self.ObjOwner.HasWeaponModifier == false then
        ENTITY.PO_SetMissile(self._Entity, MPProjectileTypes.Stake)
    end
end
-- =======================================================================================
function Ectoplasm:Client_OnCreateEntity(entity)
    -- trail
    local t = ENTITY.Create(ETypes.Trail,"trail_kolek","trailName")
    ENTITY.SetPosition(t,0,0,-1.2)
    ENTITY.AttachTrailToBones(entity,t)
    local smokefx = AddPFX("Ectoplasm_shot",1)
    ENTITY.RegisterChild(entity,smokefx)
    WORLD.AddEntity(t)
    BindSoundToEntity(entity,"weapons/Ectoplasm/Ectoplasm_onfly-loop",3,18,true,nil,nil,nil,nil,0.1)
end
-- =======================================================================================
Ectoplasm.vlen = 1
Ectoplasm.ftime = 0.3
function Ectoplasm:Trace(ex,ey,ez,sx,sy,sz)
    local entity = ENTITY.GetPtrByIndex(self.BindedActorIndex)
    ENTITY.RemoveFromIntersectionSolver(self.ObjOwner._Entity)
    ENTITY.RemoveFromIntersectionSolver(entity)
    local b,d,tx,ty,tz,nx,ny,nz,he,e = WORLD.LineTrace(ex,ey,ez,sx,sy,sz)
    ENTITY.AddToIntersectionSolver(self.ObjOwner._Entity)
    ENTITY.AddToIntersectionSolver(entity)
    return b,d,tx,ty,tz,nx,ny,nz,he,e
end
-- =======================================================================================
function Ectoplasm:Tick(delta)

    if not ENTITY.PO_IsEnabled(self._Entity) then return end

    local x,y,z = ENTITY.GetPosition(self._Entity)
    local vx,vy,vz,l  = ENTITY.GetVelocity(self._Entity) -- predkosc kolka
    local dx,dy,dz  = vx/l, vy/l, vz/l -- znormalizowany kierunek

    if not self.ObjOwner.HasWeaponModifier then
        self.ftime = self.ftime + delta
        if not self.falling and self.ftime > 0.5 then
            ENTITY.PO_EnableGravity(self._Entity,true)
            local a = 0.35
            ENTITY.SetAngularVelocity(self._Entity, dz*a,0,-dx*a)
            self.falling = true
        end
    end

    -- wyliczam zakres trace'a
    self.Rot:FromEntity(self._Entity)
    local x1,y1,z1 = self.Rot:TransformVector(0,0,self.vlen)

    local sx,sy,sz = x,y,z
    local ex,ey,ez = x+x1,y+y1,z+z1

    -- w przypadku duzej predkosci zapewniam ciaglosc sprawdzania
    if self._lastTraceStartPoint then
        sx,sy,sz = self._lastTraceStartPoint.X,self._lastTraceStartPoint.Y,self._lastTraceStartPoint.Z
    else
        self._lastTraceStartPoint = Vector:New(x,y,z)
    end
    self._lastTraceStartPoint:Set(x,y,z)

    -- czy w cos sie wbil?
    local b,d,tx,ty,tz,nx,ny,nz,he,e = self:Trace(sx,sy,sz,ex,ey,ez)
    --Game:Print("sx: "..sx..", sy: "..sy..", sz: "..sz)
    --Game:Print("ex: "..ex..", ey: "..ey..", ez: "..ez)

    local cg = ENTITY.PO_GetCollisionGroup(e)
    if CheckStartGlass(he,tx,ty,tz,0.3,vx,vy,vz) or cg==7 or cg==8 then
        return
    end

    -- tak, w cos uderzyl
    if e then
        if Game.GMode == GModes.SingleGame and ENTITY.IsWater(e) then
            self:InDeathZone(x,y,z,"wat")
            return
        end

        PlayLogicSound("RICOCHET",tx,ty,tz,8,16,Player)
        -- sprawdzam czy to entity posiada obiekt logiczny
        local obj = EntityToObject[e]
        if obj then
            --MsgBox(obj._Name)

            -- sprawdzam czy trafilem w cialo czy w jakis odpadajacy element, np kosa czy naramiennik
            if  (obj._Class == "CActor" or obj._Class == "CPlayer") and not obj.EctoplasmCanHitNotLinkedJoint then
                local joint = MDL.GetJointFromHavokBody(e,he)
                local cb = MDL.JointsLinked(e,joint,MDL.GetJointIndex(e, "root"))
                if not cb then cb = MDL.JointsLinked(e,joint,MDL.GetJointIndex(e, "k_sub_root")) end -- stare modele
                if not cb and not obj.DontTestRootLink then
                    -- wyjmuje ten obiekt z havoka i ponawiam trace'a
                    local ohe = he
                    PHYSICS.RemoveHavokBodyFromIS(ohe,true)
                    b,d,tx,ty,tz,nx,ny,nz,he,e = self:Trace(ex,ey,ez,sx,sy,sz)
                    PHYSICS.RemoveHavokBodyFromIS(ohe,false)
                    --Game:Print("przelatuje: "..joint.." "..MDL.GetJointName(e,joint))
                    if not b or not (e and EntityToObject[e]) then return end -- przelatuje
                    --MsgBox(obj._Class)
                end
            end

            if obj.OnDamage then
				obj:OnDamage(self.Damage,self.ObjOwner,AttackTypes.Ectoplasm,tx,ty,tz,nx,ny,nz,he)
            end

			if obj.bulletsFliesThru then
				--Game:Print("kolek przelatuje")
				return
			end
            -- jezeli zabilem Actora
            if (obj._Class == "CActor" or obj.IsOrganic) and obj._died then

                --Game:Print(obj._Name)
                if self.r_BindedActor then Game:Print(self.r_BindedActor._Name) end

                -- przesuwam srodek kolka w punkt, w ktory sie wbil
                if not obj.Pinned and not obj._pinnedByAI then
                    --Game:Print("przesuwam")
					PlaySound3D('impacts/stake-body'..math.random(1,2),tx,ty,tz,9,33)
                    --Game:Print(dx..", "..dy..", "..dz)
                    x,y,z = tx-dx*0.5,ty-dy*0.5,tz-dz*0.5
                    ENTITY.SetPosition(self._Entity,x,y,z)
                end
            end
        end

        local mode = 0

        -- wylaczam fizyke
        ENTITY.PO_Enable(self._Entity,false)

        -- przesuwam srodek kolka w punkt, w ktory sie wbil
        if obj and (obj._Class == "CActor" or obj._Class == "CPlayer") then -- aktora przebija
            ENTITY.SetPosition(self._Entity,tx,ty,tz)
        else
            -- przesuwam czubek kolka w punkt, w ktory sie wbil
            ENTITY.SetPosition(self._Entity,tx-dx/2,ty-dy/2,tz-dz/2)
        end

        -- przy trafieniu w actora lub playera rozwalam kolek i odpycham pawn'a
		if obj and (obj._Class == "CActor" or obj._Class == "CPlayer") and not obj._died then
			if self.ObjOwner.HasWeaponModifier == true and (Game.GMode == GModes.SingleGame or (not MPGameRules[MPCfg.GameMode].Teams or self.ObjOwner.Team ~= obj.Team)) then
				mode = 3
				local s = Templates["Ectoplasmer.CWeapon"]:GetSubClass()
				if not obj._died and obj.Health > 0 then
					if not obj._ectoBurn then
						local p = Templates["GEctoObject.CProcess"]:New(obj,s.BurnDamage,s.BurnTimeout)
						p:Init()
						obj._ectoBurn = GObjects:Add(TempObjName(),p)
						obj._ectoBurn.ObjOwner = self.ObjOwner
					else
						obj._ectoBurn.Timeout = s.BurnTimeout
					end
				end
			end
            if (not obj.NeverMove and not obj._disableHits) or obj.Health <= 0 then
           		ENTITY.PO_Hit(e,tx,ty,tz,dx,dy+1,dz)
				if obj._Class == "CPlayer" then
					ENTITY.PO_SetPlayerShocked(e)
				end
			end
        else
			if not self.r_BindedActor and ENTITY.IsFixedMesh(e) then
				mode = 1
			else
				mode = 2
			end
		end

		ENTITY.PO_Remove(self._Entity)

		-- przywiazuje do trafionego obiektu
		local joint = MDL.GetJointFromHavokBody(e,he)
		ENTITY.ComputeChildMatrix(self._Entity,e,joint)
		ENTITY.RegisterChild(e,self._Entity,true,joint)

        Templates["Ectoplasm.CItem"].OnHitSomething(self._Entity,e,mode)

        -- kasuje obiekt logiczny kolka
        GObjects:ToKill(self,true)

        -- wlaczam autodestrukcje entity kolka za 10 sec
        if Game.GMode == GModes.SingleGame then
            ENTITY.SetTimeToDie(self._Entity,8)
        else
            ENTITY.SetTimeToDie(self._Entity,3)
        end

        -- nadaje impuls trafionemu entity
        WORLD.HitPhysicObject(he,tx,ty,tz,dx*800,FRand(1,700),dz*800)
        return
    end

    -- jezeli ciagnie za soba actora to nadajemy mu predkosc (o ile nie zginal w miedzyczasie)
    if self.r_BindedActor then
        --Game:Print(self.BindedActorIndex)
        local entity = ENTITY.GetPtrByIndex(self.BindedActorIndex)
        if not entity then
            --Game:Print("koniec???")
            GObjects:ToKill(self)
            return
        end
    end

end
-- =======================================================================================
function Ectoplasm:OnHitSomething(se,e,mode)
    if not se then return end

    --Game:Print("Ectoplasm ON HIT SOMETHING")
    --ENTITY.SetPosition(se,x,y,z)

	if Game.GMode ~= GModes.MultiplayerClient and mode > 1 then
		mode = 0
	end

    if mode == 2 then
        -- roztrzaskal sie
		ENTITY.PO_Remove(se)
		ENTITY.EnableDraw(se, false, true)
    else
        ENTITY.UnregisterAllChildren(se,ETypes.Trail)
        ENTITY.KillAllChildrenByName(se,"weapons/Ectoplasm/Ectoplasm_onfly-loop")
        if ENTITY.KillAllChildrenByName(se,"Ectoplasmflame") then -- burning?
            -- add smoke
            local smokefx = AddPFX("GrenadeSmoke",1)
            PARTICLE.SetParentOffset(smokefx,0,0,0.4)
            ENTITY.RegisterChild(se,smokefx)
        end
    end

    -- decal on the wall
    if e then
		if ENTITY.IsFixedMesh(e) then
			local x,y,z = ENTITY.GetPosition(se)
			local rot = Quaternion:New_FromEntity(se)
			local x1,y1,z1 = rot:TransformVector(0, 0, -0.4)
			local x2,y2,z2 = rot:TransformVector(0, 0, 0.8)

			PlaySound3D('weapons/stake/stake_hit'..math.random(1,2),x,y,z,12)

			ENTITY.RemoveFromIntersectionSolver(se)
			local b,d,tx,ty,tz,nx,ny,nz,he,e = ENTITY.PO_LineTrace(e,x+x1,y+y1,z+z1,x+x2,y+y2,z+z2)
			if b then
				local px,py,pz = tx+nx*0.3,ty+ny*0.3,tz+nz*0.3
				if e and mode < 2 then ENTITY.SpawnDecal(e,'Ectoplasm',tx,ty,tz,nx,ny,nz) end
				local r = Quaternion:New_FromNormal(nx,ny,nz)
				if Game.GMode == GModes.SingleGame then
					local sizes = {0.7,1.4}
					for i=1,3 do
						local vx,vy,vz  = r:TransformVector(FRand(-12,12),FRand(12,25),FRand(-12,12))
						local ke = AddItem("stake_imp.CItem",sizes[math.random(1,2)],Vector:New(px+FRand(-0.1,0.1),py+FRand(-0.1,0.1),pz+FRand(-0.1,0.1)),false,Quaternion:New_FromNormal(-vx,-vy,-vz))
						ENTITY.SetVelocity(ke,vx,vy,vz)
						ENTITY.SetTimeToDie(ke,FRand(1,2))
					end
				end
				if mode == 1 then
					local smokefx = ENTITY.GetChildByName(se, "Ectoplasm_shot")
					ENTITY.UnregisterChild(se, smokefx)
					local smokefx = AddPFX("Ectoplasm_shot",1,Vector:New(tx+nx*0.1,ty+ny*0.1,tz+nz*0.1),r)
					ENTITY.RegisterChild(se, smokefx, false)
				end
				AddPFX("EctoplasmHitWall",0.25,Vector:New(px,py,pz),r)
			end
		else
			local x,y,z = ENTITY.GetWorldPosition(se)
			local obj = EntityToObject[e]
			--if obj then
				--Game:Print("Ectoplasm ON HIT SOMETHING?")
			--end
			if obj and obj.Health and (obj.Health > 0 or obj._enabledRD or obj._gibbed) then
				if obj._Class == "CActor" then
					--Game:Print("Ectoplasm ON HIT SOMETHING:body")
					PlaySound3D('impacts/stake-body'..math.random(1,2),x,y,z,12,36,false)
				elseif obj.s_SubClass and obj.s_SubClass.SoundsDefinitions and obj.s_SubClass.SoundsDefinitions.SoundHitByBullet then
					if obj.s_SubClass.SoundsDefinitions.SoundHitByBullet.samples[1] == "bullet-metal" then
						--Game:Print("Ectoplasm ON HIT SOMETHING:metal")
	--					PlaySound3D('impacts/Ectoplasm-shield'..math.random(1,3),x,y,z,12,36,false)
					else
						if not obj.SoundHitByBulletMiniGunOnly then
							obj:PlaySound("SoundHitByBullet")
						end
					end
				else
					--Game:Print("Ectoplasm ON HIT SOMETHING:rest")
				end
			else
				if Cfg.LowQualityMultiplayerSFX and Game.GMode ~= GModes.SingleGame then
					ENTITY.UnregisterChild(e, se)
					ENTITY.EnableDraw(se, false, true)
				end
				if mode == 3 and Game.GMode == GModes.MultiplayerClient then
					local _ectoBurn = ENTITY.GetChildByName(e,"GBG_acid")
					if _ectoBurn == 0 then
						local s = Templates["Ectoplasmer.CWeapon"]:GetSubClass()
						local p = Templates["GEctoObject.CProcess"]:New(e,s.BurnDamage,s.BurnTimeout)
						p:Init()
						GObjects:Add(TempObjName(),p)
					end
				end
			end
		end
    end

end
Network:RegisterMethod("Ectoplasm.OnHitSomething", NCallOn.AllClients, NMode.Reliable, "eeb")
-- =======================================================================================
function Ectoplasm:BurnFX(se)
    local x,y,z = ENTITY.GetPosition(se)
    local fxFire = AddPFX("Ectoplasmflame",0.25)
    ENTITY.RegisterChild(se,fxFire)
    PARTICLE.SetParentOffset(fxFire,0,0,1)

    BindSoundToEntity(se,"actor/hellangel/hella-throw-molotov",3,18)
    BindSoundToEntity(se,"impacts/barrel-wood-fire-loop",3,18,true,nil,nil,nil,nil,0.1)
end
Network:RegisterMethod("Ectoplasm.BurnFX", NCallOn.AllClients, NMode.Reliable, "e")
-- =======================================================================================
--
function Ectoplasm:OnCollision(x,y,z,nx,ny,nz,e,he)
	self.HPDrainDistance = 10
end