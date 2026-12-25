# Variants of the runtime of `statemachine` that switch off one part of a change of
# the state. They aren't correct: they only show what each part costs.
#
# Applies to `lib/core/statemachine_impl_.toit` of toitlang/toit#3696 at commit
# f6844b0838, which is the version before the changes were made cheaper.
#
# Usage: copy the SDK to `sdk-base` (with a real copy of `lib`), run this script,
# and run `change-cost.toit` with each `sdk-<variant>/bin/toit`.
import sys, shutil, os
F='lib/toit/lib/core/statemachine_impl_.toit'
def rep(s, a, b):
    assert s.count(a) == 1, (a, s.count(a))
    return s.replace(a, b)
def notry(s):
    return rep(s, '''    try:
      block.call
    finally: | is-exception exception |
      if is-exception:
        if not failure_: failure_ = exception
        return false
    return true''', '''    block.call
    return true''')
def noruns(s):
    return rep(s, '    change.try_: __start-runs_ __state_\n', '')
def spare(s):
    s = rep(s, '''  __change_/__StateChange__? := null
''', '''  __change_/__StateChange__? := null
  __spare_/__StateChange__? := null
''')
    s = rep(s, '''    if not change:
      __change_ = __StateChange__ next
''', '''    if not change:
      spare := __spare_
      if spare:
        __spare_ = null
        spare.next_ = next
        __change_ = spare
      else:
        __change_ = __StateChange__ next
''')
    return rep(s, '''    failure := change.failure_
    if failure: rethrow failure.value failure.trace''', '''    failure := change.failure_
    if failure: rethrow failure.value failure.trace
    if not change.cancels-self_: __spare_ = change''')
def noevent_try(s):
    # The event without try/finally (not correct: for measuring only).
    return rep(s, '''    try:
      result = block.call
    finally: | is-exception _ |
      if not __is-lent-to_ self:
        // The state doesn't change if there was an exception.
        if is-exception: __change_ = null
        __finish_ self
    return result''', '''    result = block.call
    if not __is-lent-to_ self: __finish_ self
    return result''')
def direct(s):
    # No walk over outer states, no `run`, no try: what a machine without
    # inner states, `run`, `enter` and `leave` needs at least.
    return rep(s, '''    while next := change.next_:
      // Find the outer state that stays active.
      common := next.__parent_
      while common and not __is-active_ common: common = common.__parent_
      // As `next_` is still set, a `become` is an error while leaving.
      __leave-until_ common change self
      change.next_ = null
      __state_ = next
      __enter-from_ next common change
    change.try_: __start-runs_ __state_''', '''    __state_ = change.next_
    change.next_ = null''')
V={'notry':[notry],'noruns':[noruns],'spare':[spare],'noeventtry':[noevent_try],'direct':[direct],
   'notry+noruns+spare':[notry,noruns,spare],'direct+spare':[direct,spare]}
for name, fs in V.items():
    d='sdk-'+name
    shutil.rmtree(d, ignore_errors=True); shutil.copytree('sdk-base', d)
    s=open(d+'/'+F).read()
    for f in fs: s=f(s)
    open(d+'/'+F,'w').write(s)
