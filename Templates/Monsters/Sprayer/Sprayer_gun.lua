function o:OnCreateEntity()
	MDL.SetMeshVisibility(self._Entity, "sprayer_SprejShape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_zapalovacShape", false)
end

function o:CustomOnDeathAfterRagdoll()
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "sprej"), false)
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "zapalovac1"), false)
end

function o:CustomOnGib()
	MDL.SetMeshVisibility(self._Entity, "sprayer_uv_03:SprejShape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_uv_03:zapalovacShape", false)
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "sprej"), false)
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "zapalovac1"), false)
end