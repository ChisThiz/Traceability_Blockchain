// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Traceability {
    enum Status { Created, InTransit, Delivered, Sold }

    struct Product {
        uint256 id;
        string name;
        string description;
        Status status;
        address currentOwner;
        uint256 timestamp;
    }

    // Lưu vết lịch sử: ID sản phẩm => Mảng các trạng thái
    mapping(uint256 => Product[]) public productHistory;
    mapping(uint256 => bool) public productExists;

    event ProductCreated(uint256 id, string name, address owner);
    event StatusUpdated(uint256 id, Status status, address newOwner);

    // Nhà sản xuất tạo lô hàng
    function createProduct(uint256 _id, string memory _name, string memory _description) public {
        require(!productExists[_id], "San pham da ton tai");
        
        Product memory newProduct = Product({
            id: _id,
            name: _name,
            description: _description,
            status: Status.Created,
            currentOwner: msg.sender,
            timestamp: block.timestamp
        });

        productHistory[_id].push(newProduct);
        productExists[_id] = true;
        emit ProductCreated(_id, _name, msg.sender);
    }

    // Cập nhật trạng thái (Vận chuyển/Bán lẻ)
    function updateStatus(uint256 _id, Status _status) public {
        require(productExists[_id], "San pham khong ton tai");
        
        Product memory lastState = productHistory[_id][productHistory[_id].length - 1];
        Product memory newState = Product({
            id: _id,
            name: lastState.name,
            description: lastState.description,
            status: _status,
            currentOwner: msg.sender,
            timestamp: block.timestamp
        });

        productHistory[_id].push(newState);
        emit StatusUpdated(_id, _status, msg.sender);
    }

    // Lấy toàn bộ lịch sử để truy xuất
    function getHistory(uint256 _id) public view returns (Product[] memory) {
        return productHistory[_id];
    }
}