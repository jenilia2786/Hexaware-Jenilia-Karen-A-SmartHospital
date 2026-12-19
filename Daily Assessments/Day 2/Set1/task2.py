import time

class HashTable:
    def __init__(self, size):
        self.size = size
        self.table = [[] for i in range(size)]

    def insert(self, key, value):
        index = hash(key) % self.size
        self.table[index].append((key, value))

    def search(self, key):
        index = hash(key) % self.size

        for item in self.table[index]:
            if item[0] == key:
                return item[1]

        return None


hash_table = HashTable(10)

hash_table.insert("SKU101", "Laptop")
hash_table.insert("SKU111", "Mobile")
hash_table.insert("SKU102", "Headphones")

print("Custom Hash Table Result:")
print("SKU101:", hash_table.search("SKU101"))

print("\nCollision Demonstration:")

key1 = "SKU101"
key2 = "SKU111"

print("Index of SKU101:", hash(key1) % 10)
print("Index of SKU111:", hash(key2) % 10)

if hash(key1) % 10 == hash(key2) % 10:
    print("Collision detected")
else:
    print("No collision between these two keys")


sku_dict = {}

for i in range(100000):
    sku_dict["SKU" + str(i)] = "Product" + str(i)

search_sku = "SKU99999"

start = time.perf_counter()

for i in range(1000):
    result = hash_table.search("SKU101")

custom_time = time.perf_counter() - start

start = time.perf_counter()

for i in range(1000):
    result = sku_dict.get(search_sku)

builtin_time = time.perf_counter() - start

print("\nBuilt-in HashMap Result:")
print(search_sku, ":", result)

print("\nLookup Time for 1000 Searches:")
print("Custom Hash Table:", round(custom_time, 6), "seconds")
print("Built-in Dictionary:", round(builtin_time, 6), "seconds")