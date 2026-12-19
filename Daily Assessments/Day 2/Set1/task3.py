from collections import deque

graph = {
    "cart": ["pricing"],
    "pricing": ["inventory"],
    "inventory": ["payment"],
    "payment": ["shipping"],
    "shipping": ["notification"],
    "notification": [],
    "user": ["cart"]
}


def bfs(graph, start):
    visited = set()
    queue = deque([start])
    order = []

    while queue:
        node = queue.popleft()

        if node not in visited:
            visited.add(node)
            order.append(node)

            for neighbour in graph[node]:
                if neighbour not in visited:
                    queue.append(neighbour)

    return order


def dfs(graph, node, visited, order):
    visited.add(node)
    order.append(node)

    for neighbour in graph[node]:
        if neighbour not in visited:
            dfs(graph, neighbour, visited, order)


def detect_cycle(graph):
    visited = set()
    path = set()

    def check(node):
        visited.add(node)
        path.add(node)

        for neighbour in graph[node]:
            if neighbour not in visited:
                if check(neighbour):
                    return True
            elif neighbour in path:
                return True

        path.remove(node)
        return False

    for node in graph:
        if node not in visited:
            if check(node):
                return True

    return False


print("BFS Deployment Order:")
print(bfs(graph, "user"))

visited = set()
order = []

for node in graph:
    if node not in visited:
        dfs(graph, node, visited, order)

print("\nDFS Traversal:")
print(order)

print("\nCircular Dependency Check:")
if detect_cycle(graph):
    print("Circular dependency detected")
else:
    print("No circular dependency")


graph["notification"].append("cart")

print("\nAfter Adding Circular Dependency:")

if detect_cycle(graph):
    print("Circular dependency detected")
else:
    print("No circular dependency")