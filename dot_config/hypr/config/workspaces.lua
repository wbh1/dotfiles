-- Workspace rules: https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- Keep workspaces 1-5 around when empty so Noctalia's workspace widget always
-- shows them (waybar's persistent-workspaces did this before).
for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end
