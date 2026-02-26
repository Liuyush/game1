# game1 daily workflow

This repo contains a static mini game in `新建文件夹/`.

## Daily commands (Windows)

- Start local server: `start.cmd`
- Check server status: `status.cmd`
- Stop local server: `stop.cmd`

Default URL: `http://127.0.0.1:8765`

## Notes

- Runtime files are written to `.local/` and ignored by Git.
- Game logs (`*.log`) are ignored by Git.
- If status says the port is occupied, run `stop.cmd` first.

## Git quick loop

```bash
git status
git add .
git commit -m "feat: ..."
```
