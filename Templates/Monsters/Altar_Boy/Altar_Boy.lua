o.OnInitTemplate = CActor.StdOnInitTemplate

function o:OnPrecache()
	Cache:PrecacheParticleFX("Altar_Boy_pochodnia")
	Cache:PrecacheParticleFX("Altar_Boy_blast")
	Cache:PrecacheParticleFX("monsterweap_hitground")
	Cache:PrecacheSounds({"actor/zombie/zombie-weapon-lost3", "actor/zombie/zombie-weapon-lost1", "actor/falls/fall4"})
end

function o:OnCreateEntity()
	self._AIBrain._lastThrowTime = FRand(-5, 1)
	self:BindFX("Altar_Boy_pochodnia",0.2,"Weapon",1.8,0,0)
end

function o:OnApply()
	self:BindRandomSound("ambient")
end

function o:Blast()
	self:BindFX("Altar_Boy_blast",2,"Weapon",0,0,0)
end

function o:IfMissedPlaySound()
	local brain = self._AIBrain
	if brain and brain._lastHitTime < brain._lastMissedTime then
		self:PlaySound("missed")
		if self.s_SubClass.hitGroundJoint then
			local j = MDL.GetJointIndex(self._Entity, self.s_SubClass.hitGroundJoint)
			local x,y,z = MDL.TransformPointByJoint(self._Entity,j,0,-0.75,0)

			local b,d,x1,y1,z1 = WORLD.LineTraceFixedGeom(x,y+0.2,z,x,y-0.8,z)
			if b then
				local q = Quaternion:New_FromNormal(nx,ny,nz)
				AddPFX("monsterweap_hitground",0.17, Vector:New(x1,y1,z1),q)
			end
		end
	end
end

function o:CustomOnDamage(he,x,y,z,obj, damage, type, nx, ny, nz)
    if type == AttackTypes.Demon or self._frozen then
        return false
    end

    if he then
        local t,e,j = PHYSICS.GetHavokBodyInfo(he)
        local jName = MDL.GetJointName(e,j)
		local s = self.s_SubClass
		if s.notBleedingJoints[jName] then
			if HasShieldFX[type] then
				self:PlaySound("deflect",22,52,nil,nil,x,y,z)
			end
			local s = s.ParticlesDefinitions.hitWeapon
			local q
			if nz then
				q = Quaternion:New_FromNormal(-nx,-ny,-nz)
			end
			AddPFX(s.pfx,s.scale,Vector:New(x,y,z),q)
			return true
		end
	elseif type == AttackTypes.Physics then
		return true
	end
	return false
end

o.CustomOnDeathDamage = o.CustomOnDamage