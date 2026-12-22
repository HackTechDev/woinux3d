extends GPUParticles3D
## Gerbe de gouttes qui part une fois, puis disparait.


func _ready() -> void:
	emitting = true
	finished.connect(queue_free)
