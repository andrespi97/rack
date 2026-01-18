#!/bin/bash
# Test script to verify Gateway accessibility from other devices
# Run this script from ANOTHER device on your network (192.168.1.x)

GATEWAY_IP="192.168.1.250"
NODE_IP="192.168.1.141"

echo "=== Testing Gateway Accessibility ==="
echo ""

# Test 1: Ping the Gateway IP
echo "1. Testing ICMP (ping) to Gateway IP..."
if ping -c 2 -W 2 $GATEWAY_IP > /dev/null 2>&1; then
    echo "   ✅ Ping successful"
else
    echo "   ❌ Ping failed - L2 announcement may not be working"
fi
echo ""

# Test 2: Check ARP resolution
echo "2. Checking ARP resolution..."
if command -v arp &> /dev/null; then
    arp -a | grep $GATEWAY_IP || echo "   ⚠️  No ARP entry found"
elif command -v ip &> /dev/null; then
    ip neigh show | grep $GATEWAY_IP || echo "   ⚠️  No ARP entry found"
else
    echo "   ⚠️  ARP tools not available"
fi
echo ""

# Test 3: TCP connection to port 80
echo "3. Testing TCP connection to port 80..."
if timeout 3 bash -c "cat < /dev/null > /dev/tcp/$GATEWAY_IP/80" 2>/dev/null; then
    echo "   ✅ TCP connection successful"
else
    echo "   ❌ TCP connection failed"
fi
echo ""

# Test 4: HTTP request
echo "4. Testing HTTP request..."
if command -v curl &> /dev/null; then
    if curl -s -m 3 http://$GATEWAY_IP > /dev/null; then
        echo "   ✅ HTTP request successful"
        echo "   Response preview:"
        curl -s -m 3 http://$GATEWAY_IP | head -1
    else
        echo "   ❌ HTTP request failed"
    fi
elif command -v wget &> /dev/null; then
    if wget -q -O - --timeout=3 http://$GATEWAY_IP > /dev/null; then
        echo "   ✅ HTTP request successful"
    else
        echo "   ❌ HTTP request failed"
    fi
else
    echo "   ⚠️  curl/wget not available"
fi
echo ""

# Test 5: Compare with node IP
echo "5. Testing node IP for comparison..."
if ping -c 2 -W 2 $NODE_IP > /dev/null 2>&1; then
    echo "   ✅ Node IP ($NODE_IP) is reachable"
else
    echo "   ❌ Node IP ($NODE_IP) is NOT reachable - network issue"
fi
echo ""

echo "=== Test Complete ==="
echo ""
echo "If all tests pass, you should be able to access:"
echo "  http://$GATEWAY_IP (Hubble UI)"
echo ""
echo "If tests fail, check:"
echo "  - Firewall rules on the node"
echo "  - L2 announcement configuration in Cilium"
echo "  - Network connectivity between devices"
