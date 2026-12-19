from collections import deque

graph = {
    "Chennai": ["Vellore", "Trichy"],
    "Vellore": ["Bangalore", "Salem"],
    "Trichy": ["Madurai"],
    "Bangalore": ["Coimbatore"],
    "Salem": ["Coimbatore"],
    "Madurai": ["Tirunelveli"],
    "Coimbatore": ["Erode"],
    "Erode": ["Trichy"],
    "Tirunelveli": [],
    "Hyderabad": []
}


def bfs(graph, start, target):
    queue = deque([[start]])
    visited = set()

    while queue:
        path = queue.popleft()
        node = path[-1]

        if node == target:
            return path

        if node not in visited:
            visited.add(node)

            for neighbour in graph[node]:
                if neighbour not in visited:
                    queue.append(path + [neighbour])

    return None


def dfs(graph, node, visited):
    if node not in visited:
        visited.add(node)
        print(node)

        for neighbour in graph[node]:
            dfs(graph, neighbour, visited)


print("Logistics Network Adjacency List:\n")

for hub in graph:
    print(hub, "->", graph[hub])


start = "Chennai"
destination = "Coimbatore"

route = bfs(graph, start, destination)

print("\nShortest Route using BFS:")

if route:
    print(" -> ".join(route))
    print("Number of Hops:", len(route) - 1)
else:
    print("No route found")


print("\nHubs Reachable from Chennai using DFS:")

visited = set()
dfs(graph, "Chennai", visited)