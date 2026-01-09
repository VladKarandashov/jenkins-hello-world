package com.karandashov;

import static java.lang.Thread.sleep;

public class Main {

    public static void main(String[] args) throws InterruptedException {

        System.out.println("Start app");

        for (int i = 0; i < 1000; i++) {
            sleep(1000);
            System.out.println(i);
        }

        System.out.println("App finish success!");
    }
}