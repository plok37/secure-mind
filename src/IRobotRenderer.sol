// SPDX-License-Identifier: MIT

pragma solidity 0.8.28;

interface IRobotRenderer{
  // svg rendering
  function getSVG(uint256 seed) external view returns (string memory);

  // metadata
  function getTraitsMetadata(uint256 seed) external view returns (string memory);
}