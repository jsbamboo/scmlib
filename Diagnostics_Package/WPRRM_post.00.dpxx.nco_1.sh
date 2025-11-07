#!/bin/bash

#======================================
do_step="ncrcat"
do_step="remap_vrt"
# do_step="tavg"
# do_step="ncap2_latlon"
do_step="ncks-A"

# do_latlon=".r."
do_latlon="yaml"

time_restart=(
 "2000-07-20-00000"
 "2000-07-20-00000"
 "2000-10-28-00000"
 "2000-10-28-00000"
 "2000-10-28-00000"
 "2000-10-28-00000"
 "2001-05-16-00000"
 "2001-05-16-00000"
 "2001-05-16-00000"
 "2001-05-16-00000"
 "2000-04-11-00000"
)
caseid=(
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
 "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane"
)
subcase=(
 "custom-12_ndaysx100_N50_D50000_lat0-defiop-sst305-O30Betts"
 "custom-12_ndaysx100_N50_D50000_lat0-defiop-sst300-O30Betts"
 "custom-12_ndaysx100_N50_D50000_lat0-sst300-O32Betts"
 "custom-12_ndaysx100_N50_D50000_lat0-defiop-sst305-O32Betts"
 "custom-12_ndaysx100_N50_D50000_lat0-sst300-fqrF-O32Betts"
 "custom-12_ndaysx100_N50_D50000_lat0-sst305-fqrF-O32Betts"
 "custom-12_ndaysx100_D500km_lat0-sst300-O33Betts"
 "custom-12_ndaysx100_D500km_lat0-sst305-O33Betts"
 "custom-12_ndaysx100_D500km_lat0-sst300-fqrF-O33Betts"
 "custom-12_ndaysx100_D500km_lat0-sst305-fqrF-O33Betts"
 "custom-12_ndaysx100_D500km_lat0-sst300-dpO34Betts"
)
simulation_length=(
 "100d"
 "100d"
 "300d"
 "300d"
 "300d"
 "300d"
 "500d"
 "500d"
 "500d"
 "500d"
 "100d"
)
nn=${#subcase[@]}
yaml_nc=(
 # "dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane.horiz_avg.AVERAGE.nmins_x15"
 # "dpxx.1step.Davg_Betts.h.INSTANT.nsteps_x1"
 "dpxx.5minI.Davg_Betts.h.INSTANT.nmins_x5"
 # "dpxx.1hA.Davg_Betts.h.AVERAGE.nhours_x1"
 "dpxx.1hA.Davg_more.h.AVERAGE.nhours_x1"
 "dpxx.1hI.pg2_anim.h.INSTANT.nhours_x1"
)
nfile=${#yaml_nc[@]}

vrt_coord_file=/p/lustre2/zhang73/grids/vrt_coord_scream_L128_press.Pa.nc
# cp /p/lustre2/zhang73/grids/vrt_coord_scream_L128_press.nc  /p/lustre2/zhang73/grids/vrt_coord_scream_L128_press.Pa.nc
# ncatted -O -a units,plev,o,c,'Pa'  /p/lustre2/zhang73/grids/vrt_coord_scream_L128_press.Pa.nc

drc_gp="/p/lustre1/zhang73/E3SM_simulations/wprrmxx_p3"

#------------------------------------------------------------------------------------------------------
# for ((i=0; i<2; i+=1)); do #all
for ((i=nn-1; i<nn; i+=1)); do #all
drc=${drc_gp}/${caseid[$i]}/tests/${subcase[$i]}/run
echo "-------- start: " $drc" --------"

if ! test -d $drc/post; then mkdir -p $drc/post; fi
cd $drc/post

#-------------------------------------------------
for ((ii=0; ii<nfile; ii+=1)); do #all
# for ((ii=nfile-1; ii<nfile; ii+=1)); do #all
echo "--- processing: ${yaml_nc[$ii]} ... --- "

if [[ "${do_step}" == "ncrcat" ]];then
    files=( ../${yaml_nc[$ii]}*nc )
    # if [[ ! -f "${yaml_nc[$ii]}.${simulation_length[$i]}.nc" ]];then 
    echo ${files[@]}
    if (( ${#files[@]} == 0 )); then
        echo "No matched files???"
    elif (( ${#files[@]} == 1 )); then
        cp ${files[@]} ${yaml_nc[$ii]}.${simulation_length[$i]}.nc 
    else
        ncrcat -O ${files[@]}  ${yaml_nc[$ii]}.${simulation_length[$i]}.nc
    fi
    # fi 
fi 

if [[ "${do_step}" == "remap_vrt" ]];then #need unified version!!!
if [[ "${yaml_nc}" != *"pg2"* ]];then 
# Error! after adding P0 + removing ilev vars, use ncremap --vrt_fl hit "double free or corruption (out) // Aborted (core dumped)"
# But 1.10 is ok??? source /usr/workspace/e3sm/apps/e3sm-unified/load_e3sm_unified_1.10.0_dane.sh
    cp ${yaml_nc[$ii]}.${simulation_length[$i]}.nc  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.nc
    ncks -A -v P0  /p/lustre2/zhang73/grids/vrt_coord_scream_L128.nc  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.nc
    ncks -O -x -v wqw_sec_horiz_avg  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.nc  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev.nc
    ncremap --vrt_fl=${vrt_coord_file}  -i  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev.nc  --ps_nm=ps_horiz_avg -o ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev.plev.nc
    ncks -O -v wqw_sec_horiz_avg,lat,lon,area,ilev,hyai,hybi,hyam,hybm,P0,ps_horiz_avg  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.nc  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.ilev.nc
    ncremap --vrt_fl=${vrt_coord_file}  -i  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.ilev.nc  --ps_nm=ps_horiz_avg -o ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.ilev.plev.nc
    cp ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev.plev.nc ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev_ilev.plev.nc
    ncks -A -v wqw_sec_horiz_avg  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.ilev.plev.nc  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev_ilev.plev.nc

    # rm ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.ilev.nc  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.ilev.plev.nc \
    #    ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev.nc  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev.plev.nc \
    #    ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.nc
    # exit 1
fi
fi 

if [[ "${do_step}" == "tavg" ]];then
    if [[ "${yaml_nc}" != *"nhours_x1"* ]];then 
    cdo hourmean ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev_ilev.plev.nc  ${yaml_nc[$ii]}.${simulation_length[$i]}.P0.lev_ilev.plev.hourmean.nc
    fi
    # exit 1
fi 
done  #yaml_nc
#-------------------------------------------------

if [[ "${do_step}" == "ncap2_latlon" ]];then
    # ncap2 -O -s 'lat=(lat-lat.avg())/111./1000/100;lon=lon/111./1000/100+180;'  /p/lustre1/zhang73/E3SM_simulations/wprrmxx_p3/dpxx.N50_D500000.latlonarea.nc  /p/lustre1/zhang73/E3SM_simulations/wprrmxx_p3/dpxx.N50_D500000.latlonarea_fake.nc
    if [[ "${do_latlon}" = "yaml" ]];then
        filename_latlon="dpxx.1hI.pg2_anim.h.INSTANT.nhours_x1.${simulation_length[$i]}.nc"
    fi  
    if [[ "${do_latlon}" = ".r." ]];then
        filename_latlon="../dpxx-RCE.WPRRMxx_250901_ctp_qmr.dane.scream.r.INSTANT.ndays_x100.${time_restart[$i]}.nc"
        # ncks -O -v precip_ice_surf_mass,precip_liq_surf_mass,ps,qv,T_mid,cldfrac_liq  ${name}.nc  ${name}.fake_latlon.nc
    fi 
    base=${filename_latlon##*/}
    name=${base%.nc}
    echo ${name}
    # exit 1
    cp  ${name}.nc  ${name}.fake_latlon.nc
    ncks -A /p/lustre1/zhang73/E3SM_simulations/wprrmxx_p3/dpxx.N50_D500000.latlonarea_fake.nc   ${name}.fake_latlon.nc
    # exit 1
fi 
#-------------------------------------------------

if [[ "${do_step}" == "ncks-A" ]];then
    cp dpxx.1hA.Davg_more.h.AVERAGE.nhours_x1.${simulation_length[$i]}.nc  dpxx.1hA.Davg_more_Betts.h.AVERAGE.nhours_x1.${simulation_length[$i]}.nc
    ncks -A -v shoc_cond_horiz_avg,shoc_evap_horiz_avg  dpxx.1hA.Davg_Betts.h.AVERAGE.nhours_x1.${simulation_length[$i]}.nc  dpxx.1hA.Davg_more_Betts.h.AVERAGE.nhours_x1.${simulation_length[$i]}.nc
    # exit 1
fi 

done  #subcase