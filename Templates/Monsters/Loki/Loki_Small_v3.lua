function Loki_Small_v3:CustomUpdate()
	if not ENTITY.PO_Exist(self._Entity) then
		return
	end
	if self.TimeToLive then
		self.TimeToLive = self.TimeToLive - 1
		if self.TimeToLive < 0 then
			self.TimeToLive = nil
			if debugMarek then Game:Print("time out -> explode") end
			local aiParams = self.AiParams
			self:SetAnim(aiParams.collisionAnim, false)
			self.AIenabled = false
		end
	end
end

function Loki_Small_v3:CustomOnDeath()
	self:PlaySound({'tick_big_explode'})
	GObjects:ToKill(self)

	local aiParams = self.AiParams
	for i=0,aiParams.throwItemCount do
		local x,y,z = self.Pos.X + FRand(-0.5,0.5), self.Pos.Y + FRand(0.1,1.0), self.Pos.Z + FRand(-0.5,0.5)
		local e = AddItem(aiParams.ThrowableItem, nil, Vector:New(x,y,z), true)

		local angle = math.random(0,360)
		local x = math.sin(angle) + math.cos(angle)
		local z = math.cos(angle) - math.sin(angle)
		local a = FRand(0.8,1.2)
		x = x * aiParams.meatforce[1] * a
		y = aiParams.meatforce[2] * FRand(0.8,1.2)
		z = z * aiParams.meatforce[3] * a

		MDL.ApplyVelocitiesToJointLinked(e, MDL.GetJointIndex(e,"root"), x,y,z, FRand(0,10),FRand(0,10),FRand(0,10))
	end
end

function Loki_Small_v3:Explode()
	if not self._exploded then
		self._exploded = true
		local aiParams = self.AiParams
		local x,y,z = self._groundx,self._groundy + 1.8, self._groundz
		WORLD.Explosion2(x,y,z, aiParams.Explosion.ExplosionStrength,aiParams.Explosion.ExplosionRange,self._Entity,AttackTypes.Suicide,aiParams.Explosion.Damage)

		local r = Quaternion:New_FromNormal(0,1,0)
		self:AddPFX("explode")

		-- light
		AddAction({{"Light:a[1],a[2],a[3],200,200,100, 8, 10 , 1, 0.02,0.1,0.02"}},nil,nil,x,y,z)
		if Game._EarthQuakeProc then
			local g = Templates["Grenade.CItem"]
			Game._EarthQuakeProc:Add(x,y,z, 5, g.ExplosionCamDistance, g.ExplosionCamMove, g.ExplosionCamRotate, false)
		end


		--local e = AddItem("BarrelSmall.CItem",nil,self.Pos,nil,Quaternion:New_FromEuler( 0, -self.angle, math.pi/2))
		--ENTITY.PO_Enable(e, false)
		--ENTITY.ExplodeItem(e, "../Data/Items/beczka_mala_zlom.dat", self.BarrelExplosion.streng, self.BarrelExplosion.Radius, false, false, self.BarrelExplosion.LifetimeAfterExplosion)
		--ENTITY.Release(e)
		if self.Health > 0 then
			self:OnDamage(self.Health + 2, self)
		end

		for i,obj in Game.Players do
			if Dist3D(self._groundx, self._groundy, self._groundz, obj._groundx, obj._groundy, obj._groundz) < aiParams.Explosion.ExplosionRange then
				obj:OnDamage(aiParams.Explosion.Damage, self)
			end
		end

		local actors = Actors.AliveList.Elements
		local actorsCount = Actors.AliveList.Count
		for i=actorsCount,1,-1 do
			local obj = actors[i]
			if Dist3D(self._groundx, self._groundy, self._groundz, obj._groundx, obj._groundy, obj._groundz) < aiParams.Explosion.ExplosionRange then
				obj:OnDamage(aiParams.Explosion.Damage, self)
			end
		end
	end
end
