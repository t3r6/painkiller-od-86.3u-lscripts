function Frankenstein:OnInitTemplate()
    self:SetAIBrain()
end

function o:OnPrecache()
end

function Frankenstein:CustomOnDeath()
    ENTITY.UnregisterAllChildren(self._Entity, ETypes.ParticleFX)
end

function Frankenstein:CustomOnDamage(he,x,y,z,obj, damage, type)
    if type == AttackTypes.Demon then
        return false
    else
		if type == AttackTypes.Electro then
			return true
		end
		damage = damage/2
    end
	return false, damage
end

function Frankenstein:OnCreateEntity()
	self._AIBrain._lastThrowTime = FRand(-20, -10)
	self:ReplaceFunction("CustomUpdate", nil)
	self:ReplaceFunction("CustomOnDeathUpdate",nil)
	self:BindSound("actor/mw_frankenstein/frank_loop",3,20,true)
end

function Frankenstein:Render(delta)
	local t = Templates["DriverElectro.CWeapon"]

if not self._died then

	self._points1 = {}
	self._points1[1]= Vector:New(self:GetJointPos("joint36"))
	self._points1[2]= Vector:New(self:GetJointPos("joint37"))
	self._points2 = {}
	self._points2[1]= Vector:New(ENTITY.GetPosition(self._Entity))
	self._points2[2]= Vector:New(self:GetJointPos("joint15"))
	self._points3 = {}
	self._points3[1]= Vector:New(self:GetJointPos("joint37"))
	self._points3[2]= Vector:New(self:GetJointPos("joint38"))
	self._points4 = {}
	self._points4[1]= Vector:New(self:GetJointPos("joint38"))
	self._points4[2]= Vector:New(self:GetJointPos("joint36"))
	self._points5 = {}
	self._points5[1]= Vector:New(self:GetJointPos("joint39"))
	self._points5[2]= Vector:New(self:GetJointPos("joint40"))
	self._points6 = {}
	self._points6[1]= Vector:New(self:GetJointPos("joint40"))
	self._points6[2]= Vector:New(self:GetJointPos("joint41"))
	self._points7 = {}
	self._points7[1]= Vector:New(self:GetJointPos("joint41"))
	self._points7[2]= Vector:New(self:GetJointPos("joint39"))
	self._points8 = {}
	self._points8[1]= Vector:New(self:GetJointPos("joint37"))
	self._points8[2]= Vector:New(self:GetJointPos("joint39"))
	t:DrawBezierLine(self._points1,10,3, FRand(0.05, 0.1), R3D.RGB(FRand(75,85),FRand(85,105),FRand(200,255)))
	t:DrawBezierLine(self._points2,10,3, FRand(0.05, 0.1), R3D.RGB(FRand(75,85),FRand(85,105),FRand(200,255)))
	t:DrawBezierLine(self._points3,10,3, FRand(0.05, 0.1), R3D.RGB(FRand(75,85),FRand(85,105),FRand(200,255)))
	t:DrawBezierLine(self._points4,10,3, FRand(0.05, 0.1), R3D.RGB(FRand(75,85),FRand(85,105),FRand(200,255)))
	t:DrawBezierLine(self._points5,10,3, FRand(0.05, 0.1), R3D.RGB(FRand(75,85),FRand(85,105),FRand(200,255)))
	t:DrawBezierLine(self._points6,10,3, FRand(0.05, 0.1), R3D.RGB(FRand(75,85),FRand(85,105),FRand(200,255)))
	t:DrawBezierLine(self._points7,10,3, FRand(0.05, 0.1), R3D.RGB(FRand(75,85),FRand(85,105),FRand(200,255)))
	t:DrawBezierLine(self._points8,10,3, FRand(0.05, 0.1), R3D.RGB(FRand(75,85),FRand(85,105),FRand(200,255)))

	if self._drawLighing then
		self._s0 = self._s0 + delta
		--R3D.DrawSprite1DOF(self._s1,self._s2,self._s3,self._s4,self._s5,self._s6,0.08,R3D.RGB(0,0,255),"particles/trailkolek")
		if self._s0 > 0.05 then
			self._drawLighing = nil
		end

	    local d = Templates["ElectroDisk.CItem"]
		local p = VectorA:New(self._s1,self._s2,self._s3,0)
		local x,y,z = ENTITY.GetPosition(self._Entity)
		d:RenderFX(self._s4,self._s5,self._s6,p)
		--d:RenderFX(0,0,0,p)
	end
	end
end


function o:Bindsparks()
	if not self._sparks then
		self._sparks = self:BindFX('sparks')
	end
end

function o:Endsparks()
	if self._sparks then
		PARTICLE.Die(self._sparks)
		self._sparks=nil
	end
end

function o:Charge()
	if not self._charge1 then
		self._charge1 = self:BindFX('chargestick')
		self._charge2 = self:BindFX('chargebody')
	end
end

function o:EndCharge()
	if self._charge1 then
		PARTICLE.Die(self._charge1)
		PARTICLE.Die(self._charge2)
		self._charge2=nil
		self._charge1=nil
	end
end