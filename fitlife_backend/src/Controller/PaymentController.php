<?php

namespace App\Controller;

use App\Entity\User;
use Doctrine\ORM\EntityManagerInterface;
use Stripe\Checkout\Session;
use Stripe\Stripe;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\Routing\Annotation\Route;
use Symfony\Component\HttpFoundation\RedirectResponse;

class PaymentController
{
    #[Route('/api/create-checkout/{id}', methods: ['POST'])]
    public function createCheckout(int $id, EntityManagerInterface $em): JsonResponse
    {
        $user = $em->getRepository(User::class)->find($id);

        if (!$user) {
            return new JsonResponse(['message' => 'User not found'], 404);
        }

        Stripe::setApiKey($_ENV['STRIPE_SECRET_KEY']);

        $session = Session::create([
            'payment_method_types' => ['card'],
            'mode' => 'subscription',
            'subscription_data' => [
                'trial_period_days' => 30,
            ],
            'line_items' => [[
                'price_data' => [
                    'currency' => 'mad',
                    'product_data' => [
                        'name' => 'FitLife Premium',
                    ],
                    'unit_amount' => 4900,
                    'recurring' => [
                        'interval' => 'month',
                    ],
                ],
                'quantity' => 1,
            ]],
            'success_url' => $_ENV['STRIPE_SUCCESS_URL'] . '?user=' . $user->getId(),
            'cancel_url' => $_ENV['STRIPE_CANCEL_URL'],
        ]);

        return new JsonResponse([
            'url' => $session->url,
        ]);
    }

    #[Route('/api/payment/success', methods: ['GET'])]
    public function success(Request $request, EntityManagerInterface $em): RedirectResponse
    {
        $userId = $request->query->get('user');

        $user = $em->getRepository(User::class)->find($userId);

        if ($user) {
            $user->setIsPremium(true);
            $em->flush();
        }

        return new RedirectResponse('fitlife://payment-success');
    }

    #[Route('/api/payment/cancel', methods: ['GET'])]
    public function cancel(): JsonResponse
    {
        return new JsonResponse([
            'message' => 'Payment cancelled',
        ]);
    }
    
    #[Route('/api/payment/status/{id}', methods: ['GET'])]
    public function status(int $id, EntityManagerInterface $em): JsonResponse
    {
        $user = $em->getRepository(User::class)->find($id);

        if (!$user) {
            return new JsonResponse(['message' => 'User not found'], 404);
        }

        return new JsonResponse([
            'isPremium' => $user->getIsPremium(),
        ]);
    }
}