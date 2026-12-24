"""Cosmetic IDs survive snapshots. Never accept arbitrary data or identity fields."""
import pathlib
import sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'server'))
from station import Station, Guest

server = Station("123456")
limit = 201 * 17 * 6**4 * 8**2
for i in range(1,31):
    guest = Guest(None, i)
    server.guests[i] = guest
    for code in (0, 200, limit-1, i*500001):
        server.handle(guest, ['look',code])
        assert guest.style == code
    for invalid in (-1, limit, True, 3.1, [], '3', {}, None):
        server.handle(guest,['look',invalid])
        assert guest.style == i*500001
    assert not guest.giant and not guest.hidden
actors = server.snapshot()[7]
assert len(actors)==30 and all(row[11] == row[0]*500001 for row in actors)
print('Style server • 30 valid actors, 240 invalid updates ignored')
