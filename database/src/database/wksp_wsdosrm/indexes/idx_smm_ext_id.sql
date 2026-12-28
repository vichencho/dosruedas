create unique index wksp_wsdosrm.idx_smm_ext_id on
    wksp_wsdosrm.social_media_messages (
        platform,
        external_msg_id
    );


-- sqlcl_snapshot {"hash":"366dbeda8ac180e70f885a6d891f38af2570392a","type":"INDEX","name":"IDX_SMM_EXT_ID","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <UNIQUE></UNIQUE>\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>IDX_SMM_EXT_ID</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>SOCIAL_MEDIA_MESSAGES</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PLATFORM</NAME>\n         </COL_LIST_ITEM>\n         <COL_LIST_ITEM>\n            <NAME>EXTERNAL_MSG_ID</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}