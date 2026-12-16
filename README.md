# OlePropertySet

Swift reader of OLE Property Sets defined in [MS-OLEPS](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-oleps/).


## Example Usage

Add the following line to your project's SwiftPM dependencies:
```swift
.package(url: "https://github.com/hughbe/OlePropertySet", from: "1.0.0"),
```

```swift
import CompoundFileReader
import OlePropertySet

let data = Data(contentsOfFile: "<path-to-file>.doc")!
let file = try CompoundFile(data: data)
var dataStream = try file.rootStorage["\u{0005}SummaryInformation"]!.readDataStream()
let summaryInformation = try PropertySetStream(dataStream: &dataStream)
print(summaryInformation)
```
