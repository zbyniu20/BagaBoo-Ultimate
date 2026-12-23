"""Local operator only. Stop the test server before opening its database."""
from argparse import ArgumentParser
from pathlib import Path
from profiles import Profiles

if __name__ == "__main__":
    cli=ArgumentParser()
    cli.add_argument("database",type=Path)
    actions=cli.add_mutually_exclusive_group(required=True)
    actions.add_argument("--queue",action="store_true")
    actions.add_argument("--close",type=int)
    actions.add_argument("--erase",type=int)
    actions.add_argument("--purge",action="store_true")
    args=cli.parse_args()
    if not args.database.is_file(): cli.error("Existing offline database required")
    store=Profiles(str(args.database))
    if args.queue:
        for record in store.db.execute("SELECT id,created,target,reason,zone FROM incidents WHERE closed=0 ORDER BY id"):
            print(*record)
    elif args.close:
        with store.db:
            print("Closed",store.db.execute("UPDATE incidents SET closed=1 WHERE id=? AND closed=0",(args.close,)).rowcount)
    elif args.erase:
        print("Deleted profiles",store.erase(args.erase))
    store.db.close()
