"""Pretends to be a slow, lossy internet connection between two copies of the game.

python3 tools/bad_network.py <listen port> <game port> <delay ms> <jitter ms> <loss %>
Everything sent to the listen port reaches the game late, out of order, or not at all.
"""
import heapq
import random
import select
import socket
import sys
import time

listen, game, delay, jitter, loss = (float(value) for value in sys.argv[1:6])
front = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
front.bind(("127.0.0.1", int(listen)))
back = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
back.connect(("127.0.0.1", int(game)))
friend = None
waiting = []
count = 0
while True:
    pause = max(0.0, waiting[0][0] - time.monotonic()) if waiting else 1.0
    for source in select.select([front, back], [], [], pause)[0]:
        try:
            if source is front:
                data, friend = front.recvfrom(65536)
            else:
                data = back.recv(65536)
        except ConnectionRefusedError:
            continue
        if random.random() * 100 >= loss:
            count += 1
            due = time.monotonic() + (delay + random.random() * jitter) / 1000
            heapq.heappush(waiting, (due, count, source is front, data))
    while waiting and waiting[0][0] <= time.monotonic():
        _, _, to_game, data = heapq.heappop(waiting)
        try:
            if to_game:
                back.send(data)
            elif friend:
                front.sendto(data, friend)
        except ConnectionRefusedError:
            pass
