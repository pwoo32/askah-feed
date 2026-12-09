# AH sell frame "rawCopper" error: do not patch from AskAH

Blizzard's AH sell frame sometimes gets a nil deposit and the money display
throws `MoneyFrame.lua:560 attempt to perform arithmetic on local 'rawCopper'`.
It is a harmless display error in Blizzard's own code.

Do NOT fix it by replacing GetDepositAmount (or any method) on the AH sell
frames. That was tried in 0.15.5; it taints the frame and the game then blocks
the Post button ("AskAH has been blocked from an action only available to the
Blizzard UI"). It was removed in 0.16.1. Use BugGrabber + BugSack to keep such
errors from popping up instead.
