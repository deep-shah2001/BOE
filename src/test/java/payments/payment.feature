#Feature files = HOW we test
#Java utilities = reusable technical logic
#Test data = WHAT values we test with


Feature: Payment processing

  Background:
    * url baseUrl

  @positive
  Scenario: Successful GBP payment

    Given path 'posts'
    And request
      """
      {
        "amount": 1000,
        "currency": "GBP",
        "beneficiaryBIC": "BARCGB22",
        "charges": "SHA"
      }
      """
    When method post
    Then status 201
    And match response.amount == 1000
    And match response.currency == 'GBP'


  @positive
  Scenario: Successful USD payment

    Given path 'posts'
    And request
      """
      {
        "amount": 500,
        "currency": "USD",
        "beneficiaryBIC": "CHASUS33",
        "charges": "OUR"
      }
      """
    When method post
    Then status 201
    And match response.currency == 'USD'


  @negative
  Scenario: Payment with missing currency

    Given path 'posts'
    And request
      """
      {
        "amount": 1000,
        "beneficiaryBIC": "BARCGB22",
        "charges": "SHA"
      }
      """
    When method post
    Then status 201


  @negative
  Scenario: Payment with negative amount

    Given path 'posts'
    And request
      """
      {
        "amount": -500,
        "currency": "GBP",
        "beneficiaryBIC": "BARCGB22",
        "charges": "SHA"
      }
      """
    When method post
    Then status 201

  @utility
  Scenario: Generate a unique payment reference using Java

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def paymentReference = PaymentUtils.generatePaymentReference()

    * print 'Generated payment reference:', paymentReference

    * match paymentReference contains 'PAY-'

  @reuse
  Scenario: Create payment using reusable feature

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def paymentReference = PaymentUtils.generatePaymentReference()

    * def payment =
      """
      {
        "paymentReference": "#(paymentReference)",
        "amount": 2000.00,
        "currency": "GBP",
        "beneficiaryBIC": "BARCGB22",
        "charges": "SHA"
      }
      """

    * def result = call read('create-payment.feature') payment

    * print 'Reusable feature response:', result.createdPayment

    * match result.createdPayment.paymentReference == paymentReference
    * match result.createdPayment.amount == 2000.00
    * match result.createdPayment.currency == 'GBP'

  @testdata
  Scenario: Create payment using external test data

    * def payment = read('testdata/payment-data.json')

    * print 'Payment test data:', payment

    * def result = call read('create-payment.feature') payment

    * match result.createdPayment.paymentReference == payment.paymentReference
    * match result.createdPayment.amount == payment.amount
    * match result.createdPayment.currency == payment.currency
    * match result.createdPayment.beneficiaryBIC == payment.beneficiaryBIC

  @datadriven
  Scenario Outline: Create payments using external test data

    Given path 'posts'

    And request
      """
      {
        "amount": <amount>,
        "currency": "<currency>",
        "beneficiaryBIC": "<bic>",
        "charges": "<charges>"
      }
      """

    When method post

    Then status 201

    And match response.amount == <amount>
    And match response.currency == "<currency>"
    And match response.beneficiaryBIC == "<bic>"

    Examples:
      | read('testdata/multiple-payments.json') |


  @xml @pacs008
  Scenario: Validate pacs.008 payment message

    * def paymentMessage = read('messages/pacs008.xml')

    * print paymentMessage

    * match paymentMessage.Document.FIToFICstmrCdtTrf.GrpHdr.MsgId == 'PAY-10001'

    * match paymentMessage.Document.FIToFICstmrCdtTrf.GrpHdr.NbOfTxs == 1

    * match paymentMessage.Document.FIToFICstmrCdtTrf.CdtTrfTxInf.PmtId.EndToEndId == 'E2E-10001'

    * match paymentMessage.Document.FIToFICstmrCdtTrf.CdtTrfTxInf.Dbtr.Nm == 'Test Customer'

    * match paymentMessage.Document.FIToFICstmrCdtTrf.CdtTrfTxInf.Cdtr.Nm == 'Test Beneficiary'


    * def paymentMessage =
      """
      <Document>
      <FIToFICstmrCdtTrf>
      <GrpHdr>
      <MsgId>#(paymentReference)</MsgId>
      <NbOfTxs>1</NbOfTxs>
      </GrpHdr>

      <CdtTrfTxInf>
      <PmtId>
      <EndToEndId>#(paymentReference)</EndToEndId>
      </PmtId>

      <IntrBkSttlmAmt Ccy="#(currency)">#(amount)</IntrBkSttlmAmt>

      <CdtrAgt>
      <BICFI>#(bic)</BICFI>
      </CdtrAgt>
      </CdtTrfTxInf>
      </FIToFICstmrCdtTrf>
      </Document>
      """

  @xml @dynamic
  Scenario: Build dynamic pacs.008 payment message

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def paymentReference = PaymentUtils.generatePaymentReference()

    * def amount = '2500.00'
    * def currency = 'GBP'
    * def bic = 'BARCGB22'

    * def paymentMessage = read('messages/pacs008.xml')

    * print paymentMessage

    * def messageId = karate.xmlPath(paymentMessage, '//GrpHdr/MsgId/text()')

    * def paymentAmount = karate.xmlPath(paymentMessage, '//IntrBkSttlmAmt/text()')

    * def paymentCurrency = karate.xmlPath(paymentMessage, '//IntrBkSttlmAmt/@Ccy')

    * def beneficiaryBIC = karate.xmlPath(paymentMessage, '//CdtrAgt/BICFI/text()')

    * match messageId == paymentReference
    * match paymentAmount == amount
    * match paymentCurrency == currency
    * match beneficiaryBIC == bic

  @pacs002 @status
  Scenario: Validate accepted payment status response

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def originalPaymentReference = PaymentUtils.generatePaymentReference()

    * def paymentStatus = 'ACSP'

    * def statusMessage = read('messages/pacs002.xml')

    * print statusMessage

    * def originalMessageId = karate.xmlPath(statusMessage, '//OrgnlMsgId/text()')
    * def originalEndToEndId = karate.xmlPath(statusMessage, '//OrgnlEndToEndId/text()')
    * def transactionStatus = karate.xmlPath(statusMessage, '//TxSts/text()')

    * match originalMessageId == originalPaymentReference
    * match originalEndToEndId == originalPaymentReference
    * match transactionStatus == 'ACSP'


  @negative @pacs002
  Scenario: Validate rejected payment status

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def originalPaymentReference = PaymentUtils.generatePaymentReference()

    * def rejectedMessage = read('messages/pacs002-rejected.xml')

    * print rejectedMessage

    * def originalReference = karate.xmlPath(rejectedMessage, '//OrgnlMsgId/text()')
    * def transactionStatus = karate.xmlPath(rejectedMessage, '//TxSts/text()')
    * def rejectionCode = karate.xmlPath(rejectedMessage, '//StsRsnInf/Rsn/Cd/text()')
    * def rejectionReason = karate.xmlPath(rejectedMessage, '//StsRsnInf/AddtlInf/text()')

    * match originalReference == originalPaymentReference
    * match transactionStatus == 'RJCT'
    * match rejectionCode == 'AC01'
    * match rejectionReason == 'Invalid beneficiary account number'

  @pacs004 @return
  Scenario: Validate returned payment

    * def PaymentUtils = Java.type('utilities.PaymentUtils')

    * def originalPaymentReference = PaymentUtils.generatePaymentReference()
    * def returnReference = PaymentUtils.generatePaymentReference()

    * def returnMessage = read('messages/pacs004.xml')

    * print returnMessage

    * def originalReference = karate.xmlPath(returnMessage, '//OrgnlEndToEndId/text()')
    * def returnedReference = karate.xmlPath(returnMessage, '//RtrId/text()')
    * def returnedAmount = karate.xmlPath(returnMessage, '//RtrdIntrBkSttlmAmt/text()')
    * def currency = karate.xmlPath(returnMessage, '//RtrdIntrBkSttlmAmt/@Ccy')
    * def returnReason = karate.xmlPath(returnMessage, '//RtrRsnInf/Rsn/Cd/text()')

    * match originalReference == originalPaymentReference
    * match returnedReference == returnReference
    * match returnedAmount == '1000.00'
    * match currency == 'GBP'
    * match returnReason == 'AC01'


  @camt053 @statement
  Scenario: Validate payment appears in account statement

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def paymentReference = PaymentUtils.generatePaymentReference()

    * def statement = read('messages/camt053.xml')

    * print statement

    * def statementId = karate.xmlPath(statement, '//Stmt/Id/text()')
    * def accountCurrency = karate.xmlPath(statement, '//Acct/Ccy/text()')
    * def entryAmount = karate.xmlPath(statement, '//Ntry/Amt/text()')
    * def creditDebit = karate.xmlPath(statement, '//CdtDbtInd/text()')
    * def entryStatus = karate.xmlPath(statement, '//Ntry/Sts/text()')
    * def endToEndId = karate.xmlPath(statement, '//EndToEndId/text()')

    * match statementId == 'STMT-001'
    * match accountCurrency == 'GBP'
    * match entryAmount == '1000.00'
    * match creditDebit == 'CRDT'
    * match entryStatus == 'BOOK'
    * match endToEndId == paymentReference


  @database @positive
  Scenario: Validate payment stored in database

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def DatabaseUtils = Java.type('utilities.DatabaseUtils')

    * def paymentReference = PaymentUtils.generatePaymentReference()

    * eval DatabaseUtils.setupDatabase()

    * eval DatabaseUtils.insertPayment(paymentReference, 1000.00, 'GBP', 'ACCEPTED')

    * def dbPayment = DatabaseUtils.getPayment(paymentReference)

    * print 'Payment from database:', dbPayment

    * match dbPayment.paymentReference == paymentReference
    * match dbPayment.amount == '1000.00'
    * match dbPayment.currency == 'GBP'
    * match dbPayment.status == 'ACCEPTED'

  @database @status
  Scenario: Validate payment status transition

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def DatabaseUtils = Java.type('utilities.DatabaseUtils')

    * def paymentReference = PaymentUtils.generatePaymentReference()

    * eval DatabaseUtils.setupDatabase()

    * eval DatabaseUtils.insertPayment(paymentReference, 2500.00, 'GBP', 'PENDING')

    * def pendingPayment = DatabaseUtils.getPayment(paymentReference)

    * match pendingPayment.status == 'PENDING'

    * eval DatabaseUtils.updatePaymentStatus(paymentReference, 'ACCEPTED')

    * def acceptedPayment = DatabaseUtils.getPayment(paymentReference)

    * print 'Updated payment:', acceptedPayment

    * match acceptedPayment.paymentReference == paymentReference
    * match acceptedPayment.amount == '2500.00'
    * match acceptedPayment.currency == 'GBP'
    * match acceptedPayment.status == 'ACCEPTED'


  @mq @positive
  Scenario: Send and receive payment message through queue

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def MessageQueueUtils = Java.type('utilities.MessageQueueUtils')

    * eval MessageQueueUtils.clearQueue()

    * def paymentReference = PaymentUtils.generatePaymentReference()
    * def amount = '1000.00'
    * def currency = 'GBP'
    * def bic = 'BARCGB22'

    * def paymentMessage = read('messages/pacs008.xml')

    * def paymentMessageString = karate.prettyXml(paymentMessage)

    * eval MessageQueueUtils.sendMessage(paymentMessageString)

    * match MessageQueueUtils.getQueueSize() == 1

    * def receivedMessage = MessageQueueUtils.receiveMessage()

    * print 'Message received from queue:', receivedMessage

    * match receivedMessage contains paymentReference

    * match MessageQueueUtils.getQueueSize() == 0

  @endtoend @paymentflow
  Scenario: End-to-end payment processing flow

    * def PaymentUtils = Java.type('utilities.PaymentUtils')
    * def DatabaseUtils = Java.type('utilities.DatabaseUtils')
    * def MessageQueueUtils = Java.type('utilities.MessageQueueUtils')

    # Generate unique payment reference
    * def paymentReference = PaymentUtils.generatePaymentReference()

    * def amount = '1000.00'
    * def currency = 'GBP'
    * def bic = 'BARCGB22'

    # -------------------------------
    # STEP 1 - Create pacs.008
    # -------------------------------

    * def paymentMessage = read('messages/pacs008.xml')

    * def messageId = karate.xmlPath(paymentMessage, '//GrpHdr/MsgId/text()')

    * match messageId == paymentReference


    # -------------------------------
    # STEP 2 - Send payment to MQ
    # -------------------------------

    * eval MessageQueueUtils.clearQueue()

    * def paymentMessageString = karate.prettyXml(paymentMessage)

    * eval MessageQueueUtils.sendMessage(paymentMessageString)

    * match MessageQueueUtils.getQueueSize() == 1


    # -------------------------------
    # STEP 3 - Receive payment from MQ
    # -------------------------------

    * def receivedMessageString = MessageQueueUtils.receiveMessage()

    * def receivedMessage = karate.fromString(receivedMessageString)

    * def receivedReference = karate.xmlPath(receivedMessage, '//GrpHdr/MsgId/text()')

    * match receivedReference == paymentReference

    * match MessageQueueUtils.getQueueSize() == 0


    # -------------------------------
    # STEP 4 - Store payment in DB
    # -------------------------------

    * eval DatabaseUtils.setupDatabase()

    * eval DatabaseUtils.insertPayment(paymentReference, 1000.00, 'GBP', 'PENDING')

    * def pendingPayment = DatabaseUtils.getPayment(paymentReference)

    * match pendingPayment.paymentReference == paymentReference
    * match pendingPayment.status == 'PENDING'


    # -------------------------------
    # STEP 5 - Payment processed
    # -------------------------------

    * eval DatabaseUtils.updatePaymentStatus(paymentReference, 'ACCEPTED')

    * def acceptedPayment = DatabaseUtils.getPayment(paymentReference)

    * match acceptedPayment.status == 'ACCEPTED'


    # -------------------------------
    # STEP 6 - Generate pacs.002 response
    # -------------------------------

    * def originalPaymentReference = paymentReference
    * def paymentStatus = 'ACSP'

    * def statusMessage = read('messages/pacs002.xml')

    * def responseReference = karate.xmlPath(statusMessage, '//OrgnlMsgId/text()')
    * def responseStatus = karate.xmlPath(statusMessage, '//TxSts/text()')

    * match responseReference == paymentReference
    * match responseStatus == 'ACSP'


    # -------------------------------
    # FINAL VALIDATION
    # -------------------------------

    * print 'Payment successfully processed:', paymentReference


  @xsd @xml
  Scenario: Validate pacs.008 against XSD schema

    * def XmlSchemaValidator = Java.type('utilities.XmlSchemaValidator')

    * def xmlPath = 'src/test/java/payments/messages/pacs008.xml'
    * def xsdPath = 'src/test/java/payments/messages/pacs008-practice.xsd'

    * def valid = XmlSchemaValidator.validate(xmlPath, xsdPath)

    * match valid == true


  @mock @positive
  Scenario: Validate accepted payment using mocked service

    * def WireMockUtils = Java.type('utilities.WireMockUtils')

    * eval WireMockUtils.startServer()
    * eval WireMockUtils.mockAcceptedPayment()

    Given url 'http://localhost:8089'
    And path 'payments'

    And request
      """
      {
        "amount": 1000,
        "currency": "GBP",
        "beneficiaryBIC": "BARCGB22"
      }
      """

    When method post

    Then status 200
    And match response.status == 'ACCEPTED'
    And match response.message == 'Payment processed'

    * eval WireMockUtils.stopServer()


  @mock @negative
  Scenario: Validate rejected payment using mocked service

    * def WireMockUtils = Java.type('utilities.WireMockUtils')

    * eval WireMockUtils.startServer()
    * eval WireMockUtils.mockRejectedPayment()

    Given url 'http://localhost:8089'
    And path 'payments'

    And request
      """
      {
        "amount": 1000,
        "currency": "GBP",
        "beneficiaryBIC": "INVALID"
      }
      """

    When method post

    Then status 400
    And match response.status == 'RJCT'
    And match response.reasonCode == 'AC01'
    And match response.message == 'Invalid account number'

    * eval WireMockUtils.stopServer()


  @mock @error
  Scenario: Validate downstream service failure

    * def WireMockUtils = Java.type('utilities.WireMockUtils')

    * eval WireMockUtils.startServer()
    * eval WireMockUtils.mockServerError()

    Given url 'http://localhost:8089'
    And path 'payments'

    And request
      """
      {
        "amount": 5000,
        "currency": "GBP",
        "beneficiaryBIC": "BARCGB22"
      }
      """

    When method post

    Then status 500
    And match response.status == 'ERROR'
    And match response.message == 'Downstream service unavailable'

    * eval WireMockUtils.stopServer()