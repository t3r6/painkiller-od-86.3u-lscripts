function o:OnInitTemplate()
    self:SetAIBrain()
end

function o:OnCreateEntity()
	self._lastTimeBurrow = 0
	self._komkour1	= self:BindFX("permgas")
end

function o:gas()
	self:BindFX('poisongas')
end

function o:leavemud()
	self:BindFX('leave_effect')
end

function o:startg()
	if not self._komkour1 then
		self._komkour1	= self:BindFX("permgas")
	end
	self.NeverMove = true
end

function o:endg()
	PARTICLE.Die(self._komkour1)
end

function o:visme()
	ENTITY.EnableDemonic(self._Entity,false,true)
end

function o:pin(enable)
	if self.Pinned ~= enable then
		if enable then
			self:AddTimer("delayedpin",1.0)
		else
			self.Pinned = false
			ENTITY.PO_SetPinned(self._Entity,false)
		end
	end
end