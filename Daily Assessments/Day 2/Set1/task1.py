class Node:
    def __init__(self, data):
        self.data = data
        self.left = None
        self.right = None


def insert(root, data):
    if root is None:
        return Node(data)

    if data < root.data:
        root.left = insert(root.left, data)
    elif data > root.data:
        root.right = insert(root.right, data)

    return root


def search(root, data):
    if root is None or root.data == data:
        return root

    if data < root.data:
        return search(root.left, data)

    return search(root.right, data)


def inorder(root):
    if root:
        inorder(root.left)
        print(root.data, end=" ")
        inorder(root.right)


def preorder(root):
    if root:
        print(root.data, end=" ")
        preorder(root.left)
        preorder(root.right)


def postorder(root):
    if root:
        postorder(root.left)
        postorder(root.right)
        print(root.data, end=" ")


categories = [
    "Electronics", "Clothing", "Books", "Furniture", "Beauty",
    "Grocery", "Sports", "Toys", "Mobiles", "Laptops",
    "Footwear", "Watches", "Kitchen", "Jewellery", "Stationery"
]

root = None

for category in categories:
    root = insert(root, category)

print("\nInorder Traversal:")
inorder(root)

print("\n\nPreorder Traversal:")
preorder(root)

print("\n\nPostorder Traversal:")
postorder(root)

search_category = "Mobiles"

if search(root, search_category):
    print("\n\nCategory Found:", search_category)
else:
    print("\n\nCategory Not Found")