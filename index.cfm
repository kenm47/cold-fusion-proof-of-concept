<cfsilent>
<!--- ============================================================
      Towers of Hanoi  —  ColdFusion (CFML) implementation
      State lives in the session. Peg stacks are arrays where
      index 1 is the bottom (largest) disk.
      ============================================================ --->
<cfparam name="session.pegs"       default="#structNew()#">
<cfparam name="session.numDisks"   default="4">
<cfparam name="session.moves"      default="0">
<cfparam name="session.selected"   default="">
<cfparam name="session.message"    default="">
<cfparam name="session.messageType" default="">

<cffunction name="initGame" returntype="void">
    <cfargument name="n" type="numeric" required="true">
    <cfset session.numDisks = arguments.n>
    <cfset session.pegs = { A = [], B = [], C = [] }>
    <!--- Stack disks largest (n) at bottom up to 1 on top --->
    <cfloop index="d" from="#arguments.n#" to="1" step="-1">
        <cfset arrayAppend(session.pegs.A, d)>
    </cfloop>
    <cfset session.moves = 0>
    <cfset session.selected = "">
    <cfset session.message = "New game with #arguments.n# disks. Move the whole stack to peg C.">
    <cfset session.messageType = "info">
</cffunction>

<!--- First load: set up a default game --->
<cfif structIsEmpty(session.pegs)>
    <cfset initGame(session.numDisks)>
</cfif>

<!--- ---------------- Handle actions ---------------- --->
<cfparam name="url.action" default="">
<cfparam name="url.peg"    default="">
<cfparam name="url.disks"  default="">

<cfif url.action eq "new">
    <cfset n = isNumeric(url.disks) ? int(url.disks) : session.numDisks>
    <cfif n lt 1><cfset n = 1></cfif>
    <cfif n gt 8><cfset n = 8></cfif>
    <cfset initGame(n)>
    <cflocation url="index.cfm" addtoken="false">
</cfif>

<cfif url.action eq "select" and listFindNoCase("A,B,C", url.peg)>
    <cfset clicked = url.peg>
    <cfif session.selected eq "">
        <!--- Picking up a disk --->
        <cfif arrayLen(session.pegs[clicked]) eq 0>
            <cfset session.message = "Peg #clicked# is empty — nothing to pick up.">
            <cfset session.messageType = "warn">
        <cfelse>
            <cfset session.selected = clicked>
            <cfset session.message = "Picked up the top disk from peg #clicked#. Click a peg to drop it.">
            <cfset session.messageType = "info">
        </cfif>
    <cfelse>
        <cfset src = session.selected>
        <cfif clicked eq src>
            <!--- Clicking same peg cancels the pickup --->
            <cfset session.selected = "">
            <cfset session.message = "Put the disk back on peg #src#.">
            <cfset session.messageType = "info">
        <cfelse>
            <cfset movingDisk = session.pegs[src][arrayLen(session.pegs[src])]>
            <cfset destLen = arrayLen(session.pegs[clicked])>
            <cfset destTop = destLen gt 0 ? session.pegs[clicked][destLen] : 999>
            <cfif movingDisk gt destTop>
                <cfset session.message = "Illegal move: disk #movingDisk# can't go on smaller disk #destTop#.">
                <cfset session.messageType = "error">
                <cfset session.selected = "">
            <cfelse>
                <!--- Perform the move --->
                <cfset arrayDeleteAt(session.pegs[src], arrayLen(session.pegs[src]))>
                <cfset arrayAppend(session.pegs[clicked], movingDisk)>
                <cfset session.moves = session.moves + 1>
                <cfset session.selected = "">
                <cfset minMoves = (2 ^ session.numDisks) - 1>
                <cfif arrayLen(session.pegs.C) eq session.numDisks>
                    <cfset session.message = "You solved it in #session.moves# moves! (Minimum possible: #minMoves#)">
                    <cfset session.messageType = "win">
                <cfelse>
                    <cfset session.message = "Moved disk #movingDisk# from #src# to #clicked#.">
                    <cfset session.messageType = "info">
                </cfif>
            </cfif>
        </cfif>
    </cfif>
    <cflocation url="index.cfm" addtoken="false">
</cfif>

<cfset minMoves = int((2 ^ session.numDisks) - 1)>
<cfset solved = (arrayLen(session.pegs.C) eq session.numDisks)>
</cfsilent><!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Towers of Hanoi — ColdFusion</title>
    <style>
        :root { --maxw: 60px; }
        * { box-sizing: border-box; }
        body {
            font-family: -apple-system, Segoe UI, Roboto, Helvetica, Arial, sans-serif;
            background: #0f172a; color: #e2e8f0; margin: 0; padding: 24px;
            display: flex; flex-direction: column; align-items: center; min-height: 100vh;
        }
        h1 { margin: 0 0 4px; font-weight: 700; letter-spacing: .5px; }
        .sub { color: #94a3b8; margin: 0 0 18px; font-size: 14px; }
        .controls { display: flex; gap: 16px; align-items: center; margin-bottom: 14px; flex-wrap: wrap; justify-content: center; }
        .controls a, .controls button {
            background: #1e293b; color: #e2e8f0; border: 1px solid #334155;
            padding: 8px 14px; border-radius: 8px; text-decoration: none; cursor: pointer; font-size: 14px;
        }
        .controls a:hover { background: #334155; }
        .stat { font-size: 14px; color: #cbd5e1; }
        .stat b { color: #f8fafc; }
        .msg { min-height: 22px; margin: 6px 0 18px; padding: 8px 16px; border-radius: 8px; font-size: 14px; }
        .msg.info  { background: #1e293b; color: #cbd5e1; }
        .msg.warn  { background: #422006; color: #fde68a; }
        .msg.error { background: #450a0a; color: #fecaca; }
        .msg.win   { background: #052e16; color: #bbf7d0; font-weight: 700; }
        .board { display: flex; gap: 24px; align-items: flex-end; }
        .peg-link { text-decoration: none; color: inherit; }
        .peg {
            position: relative; width: calc(var(--maxw) + 40px); height: 320px;
            display: flex; flex-direction: column-reverse; align-items: center;
            justify-content: flex-start; padding-bottom: 0; cursor: pointer;
        }
        .peg .rod {
            position: absolute; bottom: 14px; left: 50%; transform: translateX(-50%);
            width: 10px; height: 280px; background: #475569; border-radius: 5px; z-index: 0;
        }
        .peg .base {
            position: absolute; bottom: 0; left: 50%; transform: translateX(-50%);
            width: 100%; height: 14px; background: #334155; border-radius: 6px;
        }
        .disk {
            height: 26px; border-radius: 13px; margin-bottom: 4px; z-index: 1;
            display: flex; align-items: center; justify-content: center;
            font-size: 12px; font-weight: 700; color: rgba(0,0,0,.55);
            box-shadow: 0 2px 4px rgba(0,0,0,.4);
        }
        .peg.selected { background: rgba(56,189,248,.08); border-radius: 12px; }
        .peg.selected .rod { background: #38bdf8; box-shadow: 0 0 12px #38bdf8; }
        .disk.lifted { outline: 3px solid #38bdf8; transform: translateY(-8px); }
        .peg-label { margin-top: 12px; font-weight: 700; color: #94a3b8; letter-spacing: 2px; }
        .legend { color: #64748b; font-size: 13px; margin-top: 22px; max-width: 520px; text-align: center; line-height: 1.5; }
    </style>
</head>
<body>
    <h1>Towers of Hanoi</h1>
    <p class="sub">Built in ColdFusion (CFML) &middot; running on Lucee</p>

    <div class="controls">
        <span class="stat">Moves: <b><cfoutput>#session.moves#</cfoutput></b></span>
        <span class="stat">Minimum: <b><cfoutput>#minMoves#</cfoutput></b></span>
        <a href="index.cfm?action=new">Restart</a>
        <cfoutput>
        <cfloop list="3,4,5,6,7,8" index="opt">
            <a href="index.cfm?action=new&disks=#opt#"<cfif opt eq session.numDisks> style="border-color:##38bdf8;color:##38bdf8;"</cfif>>#opt# disks</a>
        </cfloop>
        </cfoutput>
    </div>

    <cfoutput>
    <div class="msg #session.messageType#">#session.message#</div>
    </cfoutput>

    <div class="board">
        <cfoutput>
        <cfset colors = ["##60a5fa","##f87171","##fbbf24","##34d399","##a78bfa","##fb923c","##f472b6","##22d3ee"]>
        <cfloop list="A,B,C" index="pegName">
            <cfset stack = session.pegs[pegName]>
            <cfset isSel = (session.selected eq pegName)>
            <a class="peg-link" href="index.cfm?action=select&peg=#pegName#">
                <div class="peg<cfif isSel> selected</cfif>">
                    <div class="rod"></div>
                    <div class="base"></div>
                    <cfloop from="1" to="#arrayLen(stack)#" index="i">
                        <cfset disk = stack[i]>
                        <cfset topIdx = arrayLen(stack)>
                        <cfset isTopLifted = (isSel and i eq topIdx)>
                        <cfset w = 20 + (disk / session.numDisks) * 80>
                        <div class="disk<cfif isTopLifted> lifted</cfif>"
                             style="width:#w#px; background:#colors[((disk-1) mod arrayLen(colors)) + 1]#;">#disk#</div>
                    </cfloop>
                </div>
            </a>
            <div class="peg-label" style="text-align:center;">#pegName#</div>
        </cfloop>
        </cfoutput>
    </div>

    <p class="legend">
        Click a peg to <b>pick up</b> its top disk, then click another peg to <b>drop</b> it.
        A larger disk can never sit on a smaller one. Click the same peg again to cancel.
        Goal: move the entire stack from <b>A</b> to <b>C</b>.
    </p>
</body>
</html>
