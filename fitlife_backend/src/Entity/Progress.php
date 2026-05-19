<?php

namespace App\Entity;

use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
class Progress
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\Column(nullable: true)]
    private ?int $weight = null;

    #[ORM\Column(nullable: true)]
    private ?int $caloriesConsumed = null;

    #[ORM\Column(nullable: true)]
    private ?int $proteinConsumed = null;

    #[ORM\Column]
    private ?\DateTimeImmutable $progressDate = null;

    #[ORM\ManyToOne(targetEntity: User::class)]
    #[ORM\JoinColumn(nullable: false)]
    private ?User $user = null;

    public function getId(): ?int { return $this->id; }

    public function getWeight(): ?int { return $this->weight; }
    public function setWeight(?int $weight): static { $this->weight = $weight; return $this; }

    public function getCaloriesConsumed(): ?int { return $this->caloriesConsumed; }
    public function setCaloriesConsumed(?int $caloriesConsumed): static { $this->caloriesConsumed = $caloriesConsumed; return $this; }

    public function getProteinConsumed(): ?int { return $this->proteinConsumed; }
    public function setProteinConsumed(?int $proteinConsumed): static { $this->proteinConsumed = $proteinConsumed; return $this; }

    public function getProgressDate(): ?\DateTimeImmutable { return $this->progressDate; }
    public function setProgressDate(\DateTimeImmutable $progressDate): static { $this->progressDate = $progressDate; return $this; }

    public function getUser(): ?User { return $this->user; }
    public function setUser(?User $user): static { $this->user = $user; return $this; }
}