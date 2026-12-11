/**
 * Class Name: OneSpanJSONHelperTestls
 *
 * Test class for the OneSpanJSONHelper class
 */

@isTest
public class OneSpanJSONHelperTest
{    
    /**
     * Test method for prepareOutboundJSON method
     */
    private static testMethod void prepareOutboundJSONTest() 
    {
        // Create custom setting for test
        OneSpanTestDataUtility.createConnectionSetting();
        
        Test.startTest();
        
            // Set parameters for call
            String packageId = 'PACKAGE_X';
            Map<String,Blob> documentMap = OneSpanTestDataUtility.createDocumentMap();
            OneSpanAPIObjects.Package_x pkg = OneSpanTestDataUtility.createPackageX(packageId,'packName','packConsent');
            String result = OneSpanValidation.comparePackageDocumentsAndMap(pkg, documentMap);
            
            // Get JSON response
            String mockResponse = JSON.serialize(pkg);
            
            // Object response    
            System.assertEquals(true, mockResponse.contains('PACKAGE_X'));  
            System.assertEquals(true, mockResponse.contains('null'));      
            mockResponse = OneSpanJSONHelper.prepareOutboundJSON(mockResponse);
            
            // Ensure after invoking the prepareOutboundJSON method all _X removed
            System.assertEquals(false, mockResponse.contains('PACKAGE_X')); 
            System.assertEquals(true, mockResponse.contains('PACKAGE')); 
            
            // Ensure after invoking the prepareOutboundJSON method all null values removed
            System.assertEquals(false, mockResponse.contains('null'));  
            String response = null;
      
        Test.stopTest();        
        
        System.assertEquals('success', result);
    }  

    /**
     * Test method for removeNullProperties — null as last property must not leave a trailing comma
     */
    private static testMethod void removeNullLastPropertyTest()
    {
        Test.startTest();

            // Null is the last property, with whitespace after the comma (as in real API responses):
            // the preceding comma must be removed
            String input    = '{"dialog": true, "redirect": null}';
            String cleaned  = OneSpanJSONHelper.prepareInboundJSON(input);
            System.assertEquals(false, cleaned.contains('null'),   'null value should be removed');
            System.assertEquals(false, cleaned.contains(','),      'trailing comma must not remain');
            Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(cleaned);
            System.assertEquals(true, (Boolean) parsed.get('dialog'), 'surviving properties must be intact');

            // Null is the last property of a nested object (e.g. settings.transactionAttributes)
            String input4   = '{"settings": {"workflows": [], "transactionAttributes": null}, "id": "abc"}';
            String cleaned4 = OneSpanJSONHelper.prepareInboundJSON(input4);
            System.assertEquals(false, cleaned4.contains('null'), 'null value should be removed');
            Map<String, Object> parsed4 = (Map<String, Object>) JSON.deserializeUntyped(cleaned4);
            System.assertEquals('abc', (String) parsed4.get('id'), 'surviving properties must be intact');
            System.assertEquals(true, ((Map<String, Object>) parsed4.get('settings')).containsKey('workflows'), 'nested properties must be intact');

            // Null is in the middle: the following comma must be consumed
            String input2   = '{"a":null,"b":1}';
            String cleaned2 = OneSpanJSONHelper.prepareInboundJSON(input2);
            System.assertEquals(false, cleaned2.contains('null'), 'null value should be removed');
            Map<String, Object> parsed2 = (Map<String, Object>) JSON.deserializeUntyped(cleaned2);
            System.assertEquals(1, (Integer) parsed2.get('b'), 'surviving properties must be intact');

            // Null is the only property
            String input3   = '{"a":null}';
            String cleaned3 = OneSpanJSONHelper.prepareInboundJSON(input3);
            System.assertEquals(false, cleaned3.contains('null'), 'null value should be removed');
            JSON.deserializeUntyped(cleaned3);

        Test.stopTest();
    }

    /**
     * Test method for removeNullProperties — further edge cases of the PB-129154 fix
     */
    private static testMethod void removeNullPropertiesEdgeCasesTest()
    {
        Test.startTest();

            // Several nulls in a row, the last one closing the object
            System.assertEquals('{"a":1}', OneSpanJSONHelper.prepareInboundJSON('{"a":1,"b":null,"c":null}'));

            // Every property is null: an empty object must remain
            System.assertEquals('{}', OneSpanJSONHelper.prepareInboundJSON('{"a": null, "b": null}'));

            // Compact JSON with a null last property (as produced by JSON.serialize)
            System.assertEquals('{"a":1}', OneSpanJSONHelper.prepareInboundJSON('{"a":1,"b":null}'));

            // Null last properties inside objects held in an array
            System.assertEquals('{"list": [{"x": 1}, {}], "k": "v"}',
                OneSpanJSONHelper.prepareInboundJSON('{"list": [{"x": 1, "y": null}, {"z": null}], "k": "v"}'));

            // Null array elements are values, not properties: they must be left alone
            System.assertEquals('{"a": [null, 1], "b": 2}', OneSpanJSONHelper.prepareInboundJSON('{"a": [null, 1], "b": 2}'));

            // Commas and brackets inside string values must not be altered
            System.assertEquals('{"msg": "a, b ,} {, [, ,]"}',
                OneSpanJSONHelper.prepareInboundJSON('{"msg": "a, b ,} {, [, ,]", "x": null}'));

            // Cleaning is idempotent (getPackage cleans the body twice: in doGet and in getPackage)
            String once = OneSpanJSONHelper.prepareInboundJSON('{"dialog": true, "redirect": null}');
            System.assertEquals(once, OneSpanJSONHelper.prepareInboundJSON(once));

            // Outbound path uses the same cleanup
            System.assertEquals('{"name":"pkg"}', OneSpanJSONHelper.prepareOutboundJSON('{"name":"pkg","description":null}'));
            System.assertEquals('{"name": "pkg"}', OneSpanJSONHelper.prepareOutboundJSON('{"name": "pkg", "description": null}'));

        Test.stopTest();
    }

    /**
     * Test method for prepareInboundJSON method
     */
    private static testMethod void prepareInboundJSONTest()
    {
        // Create custom setting for test
        OneSpanTestDataUtility.createConnectionSetting();
        
        Test.startTest();
        
            // Set parameters for call
            String packageId = 'NEW';
            OneSpanAPIObjects.Package_x pkg = OneSpanTestDataUtility.createPackageX(packageId,'packName','packConsent');
            
            // Get JSON response
            String mockResponse = JSON.serialize(pkg);
                  
            System.assertEquals(true, mockResponse.contains(packageId));  
            System.assertEquals(true, mockResponse.contains('null'));     
            mockResponse = OneSpanJSONHelper.prepareInboundJSON(mockResponse);
            
            // Values of packageId variable replaced with NEW_X because NEW is a reserved word
            System.assertEquals(true, mockResponse.contains('NEW_X'));  
            System.assertEquals(false, mockResponse.contains('null'));   

        Test.stopTest();     
    }       
}