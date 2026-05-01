forge script script/Deploy.s.sol:Deploy --broadcast --rpc-url $RPC_URL --private-key $PK

forge script script/AnvilSetup.s.sol:AnvilSetup --broadcast --rpc-url $RPC_URL --private-key $PK

cast send $ROBOT "publicMintRobot(uint256)" 1 --value 0.005ether --rpc-url $RPC_URL --private-key $PK

cast call $ROBOT "numberMinted(address)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --rpc-url $RPC_URL

// Get Seed
cast call $ROBOT "seeds(uint256)" 1 --rpc-url $RPC_URL

cast call $ROBOT "getSVG(uint256)" 0x0df19310c8f437a926a7f3342c03e109f7e9593e334781f561e9200075c766a8 --rpc-url $RPC_URL > robot_hex.txt

// Remove the `0` infront and at back
cat robot_hex.txt | sed 's/^0x//' | cut -c 65- | xxd -r -p | sed -n '1,/<\/svg>/p' > robot.svg