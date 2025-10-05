o.OnInitTemplate = empty

function o:OnApply()
    MDL.SetRagdollLinearDamping(self._Entity,0.5)
    MDL.SetRagdollAngularDamping(self._Entity,0.5)
    self:EnableRagdoll(true)
    self._enabledRD = true
    self._died = true
    self._deathTimer = 99999
end

function o:AddToTables()
	Actors:Add(self)
	GObjects.ObjNames[self._Name] = true
end

function o:RemoveFromTables()
	Actors:FastRemove(self)
end