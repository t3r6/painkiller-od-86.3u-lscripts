o.OnInitTemplate = CActor.StdOnInitTemplate

function Anubis:OnPrecache()
	Cache:PrecacheSounds({"actor/deaths/anubis", "actor/deaths/anubis2", "actor/deaths/anubis3", "actor/mw_altar_boy/aboy_swish4"})
end

function Anubis:OnCreateEntity()
	self._AIBrain._lastThrowTime = FRand(-2, 2)
	self:BindFX('koule')
	self:BindFX('prach')
	local l = self.s_SubClass.Light
	if Game._numberOfDynLigths < 3 then
		Game._numberOfDynLigths = Game._numberOfDynLigths + 1
		local obj = CloneTemplate(l.template)
		obj.Pos:Set(1,0,0)
		obj:Apply()
		ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
		self._bindedLight = obj
	end

	l = self.s_SubClass.BillBoard
	local obj = CloneTemplate(l.template)
	obj.Pos:Set(1,0,0)
	obj:Apply()
	ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
	self._bindedBill = obj
end

function Anubis:Burntip()
	self._tiplight = self:BindFX('tip')
end

function Anubis:Tipend()
	if self._tiplight then
		PARTICLE.Die(self._tiplight)
		self._tiplight = nil
	end
end

function Anubis:OnThrow(x,y,z)
    local v = Vector:New(x,y,z)
    v:Normalize()
	local q = Quaternion:New_FromNormalX(v.X, v.Y, v.Z)
    q:ToEntity(self._objTakenToThrow._Entity)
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
				self:PlaySound("hitSpear",22,52,nil,nil,x,y,z)
			end
			local s = s.ParticlesDefinitions.hitSpear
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

function o:CustomOnDeath()
	self:Tipend()
	MDL.SetMeshVisibility(self._Entity,"CarpetM1Shape",false)
	if self._bindedBill then
		GObjects:ToKill(self._bindedBill)
		self._bindedBill = nil
	end
end
--[[
function o:OnFinishAnim(anim)
	for i,v in self.s_SubClass.Deaths do
		if anim == v then
			self.DeathTimer = 1
			self:OnDamage(99999,nil,AttackTypes.OutOfLevel)
		end
	end
end]]