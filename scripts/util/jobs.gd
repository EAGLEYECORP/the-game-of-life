class_name Jobs
extends RefCounted
## Background work that also runs in a browser.
##
## On desktop, jobs go to WorkerThreadPool so heavy work (chunk meshes, the
## road graph, synthesised audio) never stalls a frame. Web builds are made
## without thread support (so they run on any static host, no special
## headers), and there a job simply runs right away on the main thread.

## Returned for a job that already ran inline.
const DONE := -2


## True when jobs run inline (web builds).
static func inline() -> bool:
	return OS.has_feature("web")


## Starts `job`; returns an id for is_done() / wait().
static func start(job: Callable, description := "") -> int:
	if inline():
		job.call()
		return DONE
	return WorkerThreadPool.add_task(job, false, description)


static func is_done(id: int) -> bool:
	return id == DONE or WorkerThreadPool.is_task_completed(id)


static func wait(id: int) -> void:
	if id != DONE and id >= 0:
		WorkerThreadPool.wait_for_task_completion(id)
