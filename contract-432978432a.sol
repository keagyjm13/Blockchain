// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract FinalBlockchain {
    struct Record {
        // Address of record creator
        address creator;
        //Address of record owner
        address owner;
        // address of record co-owner
        address coOwner;
        // record key, ex. birth, marriage, death
        string recordType;
        // record value, name(s) and date
        string recordData;
    }

    Record[] public records;

    // double nested mapping allows for us to access the index of a record and return if the address is able to view it or not
    mapping(uint => mapping(address => bool)) public viewers;

    function createRecord(address _owner, address _coOwner, string memory _type, string memory _data) public {
        // create a record to store all of the data
        Record memory record;
        record = Record({creator: msg.sender, owner: _owner, coOwner: _coOwner, recordType: _type, recordData: _data});
        //push to blockchain
        records.push(record);
        // index of record just pushed
        uint i = records.length - 1;
        // allows owner and co owner to view record
        viewers[i][_owner] = true;
        viewers[i][_coOwner] = true;
    }

    function viewAllRecords(address _user) public view returns(Record[] memory){
        uint count = 0;
        // first loop dictates how many records where requestor is the same as the owner or co owner
        for (uint i = 0; i < records.length; i++) {
            // this can now simply check viewers, more than the owners could possibly see this record anyways
            if(viewers[i][_user]){
                count++;
            }
        }

        Record[] memory viewAll = new Record[](count);
        uint index = 0;
        // second loop places the addresses in the viewAll array
        for (uint i = 0; i < records.length; i++){
            // implement same fix as above, now accounts for non-owners
            if(viewers[i][_user]){
                viewAll[index] = records[i];
                index++;
            }
        }

        return viewAll;
    }

    function viewRecord (address _user, uint index) public view returns (Record[] memory){
        Record[] memory viewOne = new Record[](1);
        // same viewers fix.. maybe come back and provide an error message if user doesnt have access
        if(viewers[index][_user]){
            viewOne[0] = records[index];
        }
        else{
            // blank record so block 0 doesnt pop up otherwise
            viewOne[0] = Record ({creator: address(0), owner: address(0), coOwner: address(0), recordType: "", recordData: ""});
        }
        return viewOne;
    }

    function addViewer(address _requestor, address _newViewer, string memory _type) public {
        // loop through records to find the record that is owned by the requestor and shares the same record type
        for (uint i = 0; i < records.length; i++){
            // checks if requestor is owner and the record type is right
            if ((records[i].owner == _requestor || records[i].coOwner == _requestor) && (compareStrings(records[i].recordType, _type))){
                // if all is good give new viewer access
                viewers[i][_newViewer] = true;
            }
        }
    }

    // stole this directly from stack overflow, could not figure out how to compare strings otherwise
    function compareStrings(string memory a, string memory b) public pure returns (bool) {
        return (keccak256(abi.encodePacked((a))) == keccak256(abi.encodePacked((b))));
    }
}