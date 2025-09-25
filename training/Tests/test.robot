*** Settings ***
Library           SeleniumLibrary
Library           RequestsLibrary
Library           Collections

Suite Setup       Open Browser To App
Suite Teardown    Close Browser

*** Variables ***
${API_URL}        https://jsonplaceholder.typicode.com/users
${BROWSER}        Chrome
${APP_URL}        http://your-app-url.com   # Replace with your actual app URL

*** Test Cases ***
TASK 1: Add First 5 Users
    ${users}=    Get Users From API    ${API_URL}    5
    FOR    ${user}    IN    @{users}
        Add Customer    ${user}
        Verify Customer Added    ${user}
    END
    Verify Customers In Table    ${users}

*** Keywords ***
Open Browser To App
    Open Browser    ${APP_URL}    ${BROWSER}
    Maximize Browser Window
    # Add login steps here if needed

Get Users From API
    [Arguments]    ${api_url}    ${count}=5
    Create Session    jsonplaceholder    ${api_url}
    ${response}=    Get    jsonplaceholder    
    Should Be Equal As Integers    ${response.status_code}    200
    ${data}=    Evaluate    ${response.json()}[:${count}]    # Take first ${count} users
    [Return]    ${data}

Add Customer
    [Arguments]    ${customer}
    # Navigate to Add Customer form if needed
    Input Text    id=name_field       ${customer['name']}
    Input Text    id=email_field      ${customer['email']}
    Input Text    id=phone_field      ${customer['phone']}
    Input Text    id=website_field    ${customer['website']}
    Click Button  id=submit_button
    Wait Until Page Contains    ${customer['name']}

Verify Customer Added
    [Arguments]    ${customer}
    ${name}=    Get Text    xpath=//td[text()="${customer['name']}"]
    Should Be Equal    ${name}    ${customer['name']}
    ${email}=    Get Text    xpath=//td[text()="${customer['email']}"]
    Should Be Equal    ${email}    ${customer['email']}
    # You can add other field verifications as needed

Verify Customers In Table
    [Arguments]    ${customers}
    FOR    ${customer}    IN    @{customers}
        Page Should Contain Element    xpath=//td[text()="${customer['name']}"]
        ${email}=    Get Text    xpath=//td[text()="${customer['email']}"]
        Should Be Equal    ${email}    ${customer['email']}
    END