*** Settings ***
Resource    ../Resources/App.resource
Resource    ../Resources/CustomerPage.resource
Library     Collections

Suite Setup    Launch Browser

*** Test Cases ***
TASK_1: ADD FIRST 5 USERS
    [Documentation]    Fetches user data and adds the first 5 users as new customers.
    Login User
    ${first5}=    Get First Five Users
    Go To Customer Page
    FOR    ${user}    IN    @{first5}
        Create Customer    ${user}
        Verify Customer Row Data    ${user}        
    END