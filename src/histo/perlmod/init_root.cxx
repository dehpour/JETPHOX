#include "TFile.h"
#include "TH1.h"
#include "TH2.h"
#include "TProfile.h"
#include "TNtuple.h"
#include "TRandom.h"

TFile *hfile;
TH1D *hp20;
TH1D *hp21;
TH1D *hp40;

void InitH1(char* path_rootfile)
{
	Double_t xx1[11] = {-2.37,-1.81,-1.52,-1.37,-0.6,0,0.6,1.37,1.52,1.81,2.37};
	// Create a new ROOT binary machine independent file.
	// Note that this file may contain any kind of ROOT objects, histograms,
	// pictures, graphics objects, detector geometries, tracks, events, etc..
	// This file is now becoming the current directory.

	// hfile = new TFile("../pawres/ggdtest_a.root","RECREATE","");
	hfile = new TFile(path_rootfile,"RECREATE","");

  // Create some histograms 
	hp20   = new TH1D("hp20","dsigmalo/dptgamma",40,10.,100.);
	hp21   = new TH1D("hp21","dsigmanlo/dptgamma",40,10.,100.);
	hp40   = new TH1D("hp40","dsigma_nlo/y_gamma",10,xx1);
  
}
