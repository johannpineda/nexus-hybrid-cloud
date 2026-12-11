import unittest
from inventory import inventory
class TestInventory(unittest.TestCase):
    def test_groups(self):
        self.assertEqual(inventory('192.168.1.2','203.0.113.2')['all']['children']['cloud']['hosts']['cloud-node']['ansible_host'],'203.0.113.2')
    def test_invalid(self):
        with self.assertRaises(ValueError): inventory('bad','203.0.113.2')
