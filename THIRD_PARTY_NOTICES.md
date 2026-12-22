# Third-Party Notices

Quorra includes the following Swift packages. The versions below are pinned in
`Quorra.xcworkspace/xcshareddata/swiftpm/Package.resolved`. Each package is
available under the Apache License, Version 2.0; a copy is included in
[`LICENSE`](LICENSE).

| Package | Version | Source |
| --- | --- | --- |
| async-http-client | 1.37.1 | https://github.com/swift-server/async-http-client |
| aws-crt-swift | 0.64.6 | https://github.com/awslabs/aws-crt-swift |
| aws-sdk-swift | 1.8.53 | https://github.com/awslabs/aws-sdk-swift |
| smithy-swift | 0.278.0 | https://github.com/smithy-lang/smithy-swift |
| swift-algorithms | 1.2.1 | https://github.com/apple/swift-algorithms |
| swift-argument-parser | 1.8.2 | https://github.com/apple/swift-argument-parser |
| swift-asn1 | 1.8.1 | https://github.com/apple/swift-asn1 |
| swift-async-algorithms | 1.1.7 | https://github.com/apple/swift-async-algorithms |
| swift-atomics | 1.3.1 | https://github.com/apple/swift-atomics |
| swift-certificates | 1.23.1 | https://github.com/apple/swift-certificates |
| swift-collections | 1.7.8 | https://github.com/apple/swift-collections |
| swift-configuration | 1.6.0 | https://github.com/apple/swift-configuration |
| swift-crypto | 5.4.0 | https://github.com/apple/swift-crypto |
| swift-distributed-tracing | 1.8.0 | https://github.com/apple/swift-distributed-tracing |
| swift-http-structured-headers | 1.7.1 | https://github.com/apple/swift-http-structured-headers |
| swift-http-types | 1.9.0 | https://github.com/apple/swift-http-types |
| swift-log | 1.16.2 | https://github.com/apple/swift-log |
| swift-nio | 2.106.1 | https://github.com/apple/swift-nio |
| swift-nio-extras | 1.35.6 | https://github.com/apple/swift-nio-extras |
| swift-nio-http2 | 1.47.0 | https://github.com/apple/swift-nio-http2 |
| swift-nio-ssl | 2.39.1 | https://github.com/apple/swift-nio-ssl |
| swift-nio-transport-services | 1.28.1 | https://github.com/apple/swift-nio-transport-services |
| swift-numerics | 1.1.1 | https://github.com/apple/swift-numerics |
| swift-service-context | 1.5.1 | https://github.com/swift-server/swift-service-context |
| swift-service-lifecycle | 2.13.0 | https://github.com/swift-server/swift-service-lifecycle |
| swift-system | 1.9.1 | https://github.com/apple/swift-system |

## Bundled OpenVPN core

The packet tunnel links a static OpenVPN core built from the sources below. Their licence texts, the OpenVPN and AWS modification source archives and Quorra's patches ship as resources of the `QuorraOpenVPN` package, which the packet tunnel links; in this repository they are under `Packages/QuorraOpenVPN/Sources/QuorraOpenVPN/Resources`. This component is not the AWS VPN Client and is not a FIPS-validated product.

| Component | Version | Licence | Source |
| --- | --- | --- | --- |
| OpenVPN 3 | 3.11.8 | MPL-2.0 | https://github.com/OpenVPN/openvpn3 |
| AWS modifications to OpenVPN 3 | 3.11.8-aws-2 | MPL-2.0 | https://amazon-source-code-downloads.s3.amazonaws.com/aws/clientvpn/openvpn3-3.11.8-aws-2.tar.gz |
| AWS-LC | 5.19.0 | Apache-2.0, ISC and others (see `AWS-LC.txt`) | https://github.com/aws/aws-lc |
| Asio | 1.40.0 | BSL-1.0 | https://github.com/chriskohlhoff/asio |
| LZ4 library | 1.11.1 | BSD-2-Clause | https://github.com/lz4/lz4 |

## Upstream Notices

The following notices are reproduced verbatim from the corresponding resolved
package versions.

### async-http-client

```text

                            The AsyncHTTPClient Project
                            ===========================

Please visit the AsyncHTTPClient web site for more information:

  * https://github.com/swift-server/async-http-client

Copyright 2017-2021 The AsyncHTTPClient Project

The AsyncHTTPClient Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

---

This product contains derivations of various scripts from SwiftNIO.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-nio
    
---
    
This product contains a derivation of "XCTest+AsyncAwait.swift" from gRPC Swift.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/grpc/grpc-swift

---

This product contains a derivation of the Tony Stone's 'process_test_files.rb'.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/tonystone/build-tools/commit/6c417b7569df24597a48a9aa7b505b636e8f73a1
    * https://github.com/tonystone/build-tools/blob/cf3440f43bde2053430285b4ed0709c865892eb5/source/xctest_tool.rb

---

This product contains a derivation of Fabian Fett's 'Base64.swift'.

  * LICENSE (Apache License 2.0):
    * https://github.com/swift-extras/swift-extras-base64/blob/b8af49699d59ad065b801715a5009619100245ca/LICENSE
  * HOMEPAGE:
    * https://github.com/fabianfett/swift-base64-kit

```

### aws-crt-swift

```text
Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.

```

### aws-sdk-swift

```text
aws-sdk-swift
Copyright 2020 Amazon.com, Inc. or its affiliates. All Rights Reserved. 

```

### smithy-swift

```text
Smithy Swift
Copyright 2019 Amazon.com, Inc. or its affiliates. All Rights Reserved.

```

### swift-asn1

```text

                            The SwiftASN1 Project
                            =====================

Please visit the SwiftASN1 web site for more information:

  * https://github.com/apple/swift-asn1

Copyright 2022 The SwiftASN1 Project

The SwiftASN1 Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

---

This product contains derivations of various scripts from SwiftNIO.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-nio
    
---

This product contains derivations of various scripts from Swift OpenAPI Generator.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-openapi-generator

```

### swift-certificates

```text

                            The SwiftCertificates Project
                            =====================

Please visit the SwiftCertificates web site for more information:

  * https://github.com/apple/swift-certificates

Copyright 2022 The SwiftCertificates Project

The SwiftCertificates Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

---

This product contains derivations of various scripts from SwiftNIO.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-nio
    
---

This product contains test data derived from Webpki.

  * LICENSE (ISC):
    * https://github.com/briansmith/webpki/blob/main/LICENSE
  * HOMEPAGE:
    * https://github.com/briansmith/webpki/
    
---

This product contains derivations of various ASN1 types from SwiftASN1.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-asn1

---

This product contains test vectors from pyca/cryptography.

  * LICENSE (Apache License 2.0):
    * https://github.com/pyca/cryptography/blob/main/LICENSE.APACHE
  * HOMEPAGE:
    * https://github.com/pyca/cryptography

---

This product contains code to calculate and decompose UNIX timestamps derived from musl libc.

  * LICENSE (MIT):
    * https://git.musl-libc.org/cgit/musl/tree/COPYRIGHT
  * HOMEPAGE:
    * https://musl.libc.org
    
---
    
This product contains derivations of various scripts from SwiftNIO SSH.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-nio-ssh
    
---

This product contains derivations of various scripts from Swift OpenAPI Generator.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-openapi-generator

```

### swift-configuration

```text

                       The SwiftConfiguration Project
                       =================================

Please visit the SwiftConfiguration web site for more information:

  * https://github.com/apple/swift-configuration

Copyright 2025 The SwiftConfiguration Project

The SwiftConfiguration Project licenses this file to you under the Apache
License, version 2.0 (the "License"); you may not use this file except in
compliance with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

-------------------------------------------------------------------------------

This repository contains the gyb script from the swiftlang/swift repository.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/swiftlang/swift

---

This repository contains a modified copy of the test-examples.sh script the apple/swift-openapi-generator repository.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-openapi-generator

---

```

### swift-crypto

```text
                            The SwiftCrypto Project
                            =======================

Please visit the SwiftCrypto web site for more information:

  * https://github.com/apple/swift-crypto

Copyright 2019 The SwiftCrypto Project

The SwiftCrypto Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.<component>.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

-------------------------------------------------------------------------------

This product contains test vectors from Google's wycheproof project.

  * LICENSE (Apache License 2.0):
    * https://github.com/C2SP/wycheproof/blob/31387e2cd596587c859c611027b6a44d2e2b65ff/LICENSE
  * HOMEPAGE:
    * https://github.com/google/wycheproof

---

This product contains a derivation of various files from SwiftNIO.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-nio

```

### swift-http-types

```text

                            The Swift HTTP Types Project
                            ====================================

Please visit the Swift HTTP Types web site for more information:

  * https://github.com/apple/swift-http-types

Copyright 2023 The Swift HTTP Types Project

The Swift HTTP Types Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.<component>.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

-------------------------------------------------------------------------------

This product contains a derivation of various scripts from SwiftNIO.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-nio

```

### swift-log

```text

                            The SwiftLog Project
                            ========================

Please visit the SwiftLog web site for more information:

  * https://github.com/apple/swift-log

Copyright 2018, 2019 The SwiftLog Project

The SwiftLog Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.<component>.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

-------------------------------------------------------------------------------

This product contains a derivation of the lock implementation and various
scripts from SwiftNIO.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-nio

```

### swift-nio-extras

```text

                            The SwiftNIO Project
                            ====================

Please visit the SwiftNIO web site for more information:

  * https://github.com/apple/swift-nio

Copyright 2017, 2018 The SwiftNIO Project

The SwiftNIO Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.<component>.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

-------------------------------------------------------------------------------

This product contains a derivation of the Tony Stone's 'process_test_files.rb'.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://codegists.com/snippet/ruby/generate_xctest_linux_runnerrb_tonystone_ruby

---

This product contains a derivation of "HTTP1ProxyConnectHandler.swift" and accompanying tests from AsyncHTTPClient.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/swift-server/async-http-client

---

This product contains a vendored copy of zlib with symbols prefixed as "cnioextras_z_".

  * LICENSE (zlib License):
    * https://www.zlib.net/zlib_license.html
  * HOMEPAGE:
    * https://www.zlib.net/

---

```

### swift-nio-http2

```text

                            The SwiftNIO Project
                            ====================

Please visit the SwiftNIO web site for more information:

  * https://github.com/apple/swift-nio

Copyright 2017, 2018 The SwiftNIO Project

The SwiftNIO Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.<component>.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

-------------------------------------------------------------------------------

This product is heavily influenced by Netty.

  * LICENSE (Apache License 2.0):
    * https://github.com/netty/netty/blob/4.1/LICENSE.txt
  * HOMEPAGE:
    * https://netty.io

---

This product contains a derivation of the Tony Stone's 'process_test_files.rb'.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://codegists.com/snippet/ruby/generate_xctest_linux_runnerrb_tonystone_ruby

---

The unit tests make use of 'hpack-test-case' by jxck, summerwind, kazu-yamamoto, and tatsuhiro-t.

  * LICENSE (MIT):
    * https://opensource.org/licenses/MIT
  * HOMEPAGE:
    * https://github.com/http2jp/hpack-test-case

---

This product contains a fuzz testing harness derived from Swift Protobuf.

  * LICENSE (Apache License 2.0):
    * https://github.com/apple/swift-protobuf/blob/main/LICENSE.txt
  * HOMEPAGE:
    * https://github.com/apple/swift-protobuf

---

This product contains a graceful shutdown connection manager derived from gRPC Swift NIO Transport.

  * LICENSE (Apache License 2.0):
    * https://github.com/grpc/grpc-swift-nio-transport/blob/main/LICENSE
  * HOMEPAGE:
    * https://github.com/gRPC/gRPC-swift-nio-transport

```

### swift-nio-ssl

```text

                            The SwiftNIO Project
                            ====================

Please visit the SwiftNIO web site for more information:

  * https://github.com/apple/swift-nio

Copyright 2017, 2018 The SwiftNIO Project

The SwiftNIO Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.<component>.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

-------------------------------------------------------------------------------

This product is heavily influenced by Netty.

  * LICENSE (Apache License 2.0):
    * https://github.com/netty/netty/blob/4.1/LICENSE.txt
  * HOMEPAGE:
    * https://netty.io

---

This product contains a derivation of the Tony Stone's 'process_test_files.rb'.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://codegists.com/snippet/ruby/generate_xctest_linux_runnerrb_tonystone_ruby

---

This product contains code derived from grpc-swift.

  * LICENSE (Apache License 2.0):
    * https://github.com/grpc/grpc-swift/blob/0.7.0/LICENSE
  * HOMEPAGE:
    * https://github.com/grpc/grpc-swift

---

This product contains code from boringssl.

  * LICENSE (Combination ISC and OpenSSL license)
    * https://boringssl.googlesource.com/boringssl/+/refs/heads/master/LICENSE
  * HOMEPAGE:
    * https://boringssl.googlesource.com/boringssl/


```

### swift-nio

```text

                            The SwiftNIO Project
                            ====================

Please visit the SwiftNIO web site for more information:

  * https://github.com/apple/swift-nio

Copyright 2017, 2018 The SwiftNIO Project

The SwiftNIO Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.<component>.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

-------------------------------------------------------------------------------

This product is heavily influenced by Netty.

  * LICENSE (Apache License 2.0):
    * https://github.com/netty/netty/blob/4.1/LICENSE.txt
  * HOMEPAGE:
    * https://netty.io

---

This product contains NodeJS's llhttp.

  * LICENSE (MIT):
    * https://github.com/nodejs/llhttp/blob/1e1c5b43326494e97cf8244ff57475eb72a1b62c/LICENSE-MIT
  * HOMEPAGE:
    * https://github.com/nodejs/llhttp

---

This product contains "cpp_magic.h" from Thomas Nixon & Jonathan Heathcote's uSHET

  * LICENSE (MIT):
    * https://github.com/18sg/uSHET/blob/c09e0acafd86720efe42dc15c63e0cc228244c32/lib/cpp_magic.h
  * HOMEPAGE:
    * https://github.com/18sg/uSHET

---

This product contains "sha1.c" and "sha1.h" from FreeBSD (Copyright (C) 1995, 1996, 1997, and 1998 WIDE Project)

  * LICENSE (BSD-3):
    * https://opensource.org/licenses/BSD-3-Clause
  * HOMEPAGE:
    * https://github.com/freebsd/freebsd-src

---

This product contains a derivation of Fabian Fett's 'Base64.swift'.

  * LICENSE (Apache License 2.0):
    * https://github.com/swift-extras/swift-extras-base64/blob/b8af49699d59ad065b801715a5009619100245ca/LICENSE
  * HOMEPAGE:
    * https://github.com/fabianfett/swift-base64-kit

---

This product contains a derivation of "XCTest+AsyncAwait.swift" & "StructuredConcurrencyHelpers" from AsyncHTTPClient.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/swift-server/async-http-client

---

This product contains a derivation of "_TinyArray.swift" from SwiftCertificates.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-certificates

---

This product contains a derivation of the mocking infrastructure from Swift System.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-system

---

This product contains a derivation of "TokenBucket.swift" from Swift Package Manager.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/swiftlang/swift-package-manager

```

### swift-service-context

```text

                      The Swift Service Context Project
                            =====================

Please visit the Swift Service Context web site for more information:

  * https://github.com/apple/swift-asn1

Copyright 2024 The Swift Service Context Project

The Swift Service Context Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

  https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

---

This product contains derivations of benchmarking code from Swift Distributed Tracing.

  * LICENSE (Apache License 2.0):
    * https://www.apache.org/licenses/LICENSE-2.0
  * HOMEPAGE:
    * https://github.com/apple/swift-distributed-tracing    

```

### swift-service-lifecycle

```text

The ServiceLifecycle Project
===========================

Please visit the ServiceLifecycle web site for more information:

* https://github.com/swift-server/swift-service-lifecycle

Copyright 2019-2023 The ServiceLifecycle Project

The ServiceLifecycle Project licenses this file to you under the Apache License,
version 2.0 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at:

https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
License for the specific language governing permissions and limitations
under the License.

Also, please refer to each LICENSE.txt file, which is located in
the 'license' directory of the distribution file, for the license terms of the
components that this product depends on.

---

This product contains derivations of the Lock and LockedValueBox implementations from SwiftNIO.

* LICENSE (Apache License 2.0):
* https://www.apache.org/licenses/LICENSE-2.0
* HOMEPAGE:
* https://github.com/apple/swift-nio

---

This product uses swift-async-algorithms.

* LICENSE (Apache License 2.0):
* https://www.apache.org/licenses/LICENSE-2.0
* HOMEPAGE:
* https://github.com/apple/swift-async-algorithms

---

```
