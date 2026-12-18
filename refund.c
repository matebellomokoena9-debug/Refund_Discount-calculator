/*Name : Keele Mokoena*/
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>

#define MAX_PRODUCTS 15
#define NAME_LENGTH 50


/* Storing information of each product*/

char names[MAX_PRODUCTS][NAME_LENGTH];

double originalPrices[MAX_PRODUCTS];
int quantities[MAX_PRODUCTS];

double discountRates[MAX_PRODUCTS];
double discountAmounts[MAX_PRODUCTS];
double finalUnitPrices[MAX_PRODUCTS];

int returnedQuantities[MAX_PRODUCTS];

double refundRates[MAX_PRODUCTS];
double restockingRates[MAX_PRODUCTS];

double purchaseTotals[MAX_PRODUCTS];
double refundAmounts[MAX_PRODUCTS];
double restockingFees[MAX_PRODUCTS];
double finalRefunds[MAX_PRODUCTS];

/*Read a line of text from the user*/

void readText(const char *message, char *buffer, int size){
    while(1){
        printf("%s", message);

        if (fgets(buffer,size,stdin)==NULL){
            printf("Input error, Try again.\n");
            exit(EXIT_FAILURE);
        }

        buffer[strcspn(buffer, "\n")]= '\0';

        if(strlen(buffer) >0){
            return;
        }

        printf("Input cannot be empty, Please try again. \n");
    }
}

/*Reading the numbers of the items within a specified range*/

double readDouble(const char *message, double min, double max) {
    char input[50];
    double value;
    char extra;

    while (1) {
        printf("%s", message);

        if (fgets(input, sizeof(input), stdin) == NULL) {
            printf("Input error.\n");
            exit(EXIT_FAILURE);
        }

        if (sscanf(input, " %lf %c", &value, &extra) == 1 &&
            value >= min && value <= max) {
            return value;
        }

        printf("Invalid input. Enter a number between %.2f and %.2f.\n",
               min, max);
    }
}

/*Reading the integer with given range */


int readInt(const char *message, int min, int max) {
    int value;

    while (1) {
        printf("%s", message);

        if (scanf("%d", &value) == 1) {

            if (value >= min && value <= max) {
                while (getchar() != '\n');
                return value;
            }
        }

        printf("Invalid input. Enter a whole number between %d and %d.\n",
               min, max);

        /* Clear invalid input*/
        while (getchar() != '\n');
    }
}

/* Calculations of discount*/
double calculateDiscount(double price, double discountRate){
    return price * discountRate / 100.0;
}

/* Calculation  of the price after discount*/

double calculateFinalprice( double price, double discount){
    return price - discount;
}

/* calculation of refund amount*/

double calculateRefund(double price, int returnedQuantity,
                       double refundRate) {

    double totalPrice;
    double refund;

    totalPrice = price * returnedQuantity;
    refund = totalPrice * refundRate / 100.0;

    return refund;
}

double calculateRestokingFee( double refund, double feeRate){
    return refund * feeRate / 100.0;
}

/* The final refund*/

double calculateFinalRefund( double refund, double fee){
    return refund - fee;
}

/* Total summary of one product each*/

void displayResults(int productCount) {

    printf("\n============================================\n");
    printf("       SHOPPING REFUND AND DISCOUNT RESULTS\n");
    printf("============================================\n");

    for (int i = 0; i < productCount; i++) {

        printf("\nProduct %d: %s\n", i + 1, names[i]);

        printf("Original Price:       €%.2f\n", originalPrices[i]);
        printf("Quantity Purchased:   %d\n", quantities[i]);

        printf("Discount Rate:        %.2f%%\n", discountRates[i]);
        printf("Discount Amount:      €%.2f\n", discountAmounts[i]);
        printf("Final Unit Price:     €%.2f\n", finalUnitPrices[i]);

        printf("Returned Quantity:    %d\n", returnedQuantities[i]);

        printf("Refund Rate:          %.2f%%\n", refundRates[i]);
        printf("Restocking Rate:      %.2f%%\n", restockingRates[i]);

        printf("Purchase Total:       €%.2f\n", purchaseTotals[i]);
        printf("Refund Amount:        €%.2f\n", refundAmounts[i]);
        printf("Restocking Fee:       €%.2f\n", restockingFees[i]);

        printf("--------------------------------------------\n");
        printf("FINAL REFUND:         €%.2f\n", finalRefunds[i]);
        printf("============================================\n");
    }
}

void enterProduct(int i) {

    printf("\n========== ENTER PRODUCT %d ==========\n", i + 1);

    readText("Enter product name: ", names[i], NAME_LENGTH);

    originalPrices[i] =
        readDouble("Enter original unit price (€): ", 0.01, 1000000);

    quantities[i] =
        readInt("Enter quantity purchased: ", 1, 10000);

    discountRates[i] =
        readDouble("Enter discount rate (%): ", 0, 100);

    returnedQuantities[i] =
        readInt("Enter returned quantity: ", 0, quantities[i]);

    refundRates[i] =
        readDouble("Enter refund rate (%): ", 0, 100);

    restockingRates[i] =
        readDouble("Enter restocking fee rate (%): ", 0, 100);
}

/*Product discount*/

void calculateProductDiscount(int i) {

    discountAmounts[i] =
        calculateDiscount(originalPrices[i], discountRates[i]);

    finalUnitPrices[i] =
        calculateFinalprice(originalPrices[i], discountAmounts[i]);
}

/*Product refund*/

void calculateProductRefund(int i) {

    purchaseTotals[i] =
        finalUnitPrices[i] * quantities[i];

    refundAmounts[i] =
        calculateRefund(finalUnitPrices[i],
                        returnedQuantities[i],
                        refundRates[i]);

    restockingFees[i] =
        calculateRestokingFee(refundAmounts[i],
                              restockingRates[i]);

    finalRefunds[i] =
        calculateFinalRefund(refundAmounts[i],
                             restockingFees[i]);
}


int main() {

    int productCount;

    printf("============================================\n");
    printf("   SHOPPING REFUND AND DISCOUNT CALCULATOR\n");
    printf("============================================\n");

    productCount = readInt(
        "Enter number of products (1-15): ", 1, MAX_PRODUCTS
    );

    /* Enter product information */

    for (int i = 0; i < productCount; i++) {
        enterProduct(i);
    }

    /* Calculate discounts and refunds */

    for (int i = 0; i < productCount; i++) {

        calculateProductDiscount(i);

        calculateProductRefund(i);
    }

    /* Display all product results */

    displayResults(productCount);

    printf("\nThank you for using the calculator!\n");

    return 0;
}




