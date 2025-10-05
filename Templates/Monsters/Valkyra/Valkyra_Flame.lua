
function o:OnPrecache()
	Cache:PrecacheParticleFX("Valkyra_Flame")
	Cache:PrecacheParticleFX("flamewarp")
	Cache:PrecacheParticleFX("masoburn")
	Cache:PrecacheParticleFX("pochodnia_ghost")
end

function Valkyra_Flame:OnCreateEntity()
	self:BindSound("actor/mw_valkyr/valkyra_loop",5,15,true)
	self:BindFX("smoke")
   self._AIBrain._lastThrowTime = FRand(-3, 3)

   	l = self.s_SubClass.BillBoard
		if l then
			local obj = CloneTemplate(l.template)
			obj.Pos:Set(0,0.5,0)
			obj:Apply()
			ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
			self._bindedBill = obj
			local obj = CloneTemplate(l.template)
			obj.Pos:Set(0,1.1,0)
			obj:Apply()
			ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
			self._bindedBill2 = obj
		end


end

function Valkyra_Flame:OnInitTemplate()
    self:SetAIBrain()

end


function Valkyra_Flame:CustomOnDeath()
    ENTITY.UnregisterAllChildren(self._Entity, ETypes.ParticleFX)
 local tdj = self.s_SubClass.DeathJoints
    if tdj then
        local size = self.burnPFXSize
        for i=1,table.getn(tdj) do
            self:BindFX(self.burnPFX, size, tdj[i])
        end
    end
	if not self._gibbed then
		self:BindFX("warp")
	end

end

function Valkyra_Flame:CustomOnDeathAfterRagdoll()
    ENTITY.UnregisterAllChildren(self._Entity, ETypes.ParticleFX)
 local tdj = self.s_SubClass.DeathJoints
    if tdj then
        local size = self.burnPFXSize
        for i=1,table.getn(tdj) do
            self:BindFX(self.burnPFX, size, tdj[i])
        end
    end
	if not self._gibbed then
		self:BindFX("warp")
	end

end